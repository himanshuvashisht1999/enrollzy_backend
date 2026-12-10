<?php

namespace App\Http\Controllers\Admin\Hr;

use App\Http\Controllers\Controller;
use App\Models\Customer;
use App\Models\CustomerCategory;
use App\Models\CustomerField;
use App\Models\UserCustomerField;
use App\Models\Institute;
use Illuminate\Http\Request;
use Yajra\DataTables\DataTables;
use Illuminate\Support\Facades\Validator;
use App\Imports\CustomerImport;
use App\Exports\CustomerSampleExport;
use Maatwebsite\Excel\Facades\Excel;
use Exception;
use Illuminate\Routing\Controllers\HasMiddleware;
use Illuminate\Routing\Controllers\Middleware;

class CustomerController extends Controller implements HasMiddleware
{
    public static function middleware(): array
    {
        return [
            new Middleware('can:customer-browse', only: ['index']),
            new Middleware('can:customer-read', only: ['show']),
            new Middleware('can:customer-add', only: ['create', 'store', 'import', 'downloadSample']),
            new Middleware('can:customer-edit', only: ['edit', 'update']),
            new Middleware('can:customer-delete', only: ['destroy']),
        ];
    }

    public function index(Request $request)
    {
        if ($request->ajax()) {
            $data = Customer::with('category');
            \App\Support\Leads\LeadAccess::scope($data); // 28 Nov 2026 (Lead Hub): only the lead pools given to this staff member

            if (!$request->filled('filter_name') && !$request->filled('filter_phone')) {
                $data->whereRaw('1 = 0');
            } else {
                if ($request->filled('filter_name')) {
                    $data->where('name', $request->filter_name);
                }
                if ($request->filled('filter_phone')) {
                    // any way of writing the number finds the student (stored as 10 digits, App\Support\Phone)
                    $ten = \App\Support\Phone::ten($request->filter_phone);
                    $v = $ten ? \App\Support\Phone::variants($ten) : [$request->filter_phone];
                    $data->where(fn ($q) => $q->whereIn('phone', $v)->orWhereIn('mobile', $v));
                }
            }

            $data = $data->latest();

            return DataTables::of($data)
                ->addIndexColumn()
                ->addColumn('status', function ($row) {
                    return GetStatusBadge($row->status);
                })
                ->addColumn('category_name', function ($row) {
                    return $row->category->name ?? '<span class="text-muted">No Category</span>';
                })
                ->addColumn('action', function ($row) {
                    $btn = '<div class="btn-group">';
                    $btn .= '<a href="' . route('admin.customers.main.index.edit', encrypt($row->id)) . '" class="btn btn-sm btn-soft-primary"><i class="fas fa-edit"></i></a>';
                    $btn .= '</div>';
                    return $btn;
                })
                ->rawColumns(['status', 'category_name', 'action'])
                ->make(true);
        }

        $master_categories = CustomerCategory::where('parent_id', 0)
            ->where('status', 'active')
            ->get();

        return view('admin.customers.index', compact('master_categories'));
    }

    public function create()
    {
        $institutes = Institute::all();
        $categories = CustomerCategory::where('parent_id', 0)
            ->with('childrenRecursive')
            ->get();
        $interested_ins = \App\Models\InterestedIn::where('status', 'active')->get();
        $sessions = \App\Models\CustomerSession::where(function($q) {
            $q->where('status', 1)->orWhere('status', 'active');
        })->get();
        
        $fields = CustomerField::where('status', 'active')
            ->orderBy('sequence', 'asc')
            ->get();

        $universities = \App\Models\Organisation::with('campuses')->where('status', 1)->get();
        $courses = \App\Models\Course::where('status', 1)->get();
        $program_levels = \App\Models\ProgramLevel::where('status', 1)->get();
        $program_types = \App\Models\ProgramType::where('status', 1)->get();
        $school_types = \App\Models\CampusTypeNew::where('status', 1)->get();
        $course_program_types = \Illuminate\Support\Facades\DB::table('course_program_type')->get();

        return view('admin.customers.create', compact('institutes', 'categories', 'fields', 'interested_ins', 'sessions', 'universities', 'courses', 'program_levels', 'program_types', 'school_types', 'course_program_types'));
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'phone' => 'required',
            'category_id' => 'required',
        ]);

        if ($validator->fails()) {
            return redirect()->back()->with('error', $validator->errors()->first())->withInput();
        }

        // 28 Nov 2026: one phone format (10 digits) and never two students with the same number
        $ten = \App\Support\Phone::ten($request->phone);
        if (!$ten) {
            return redirect()->back()->with('error', 'Please enter a valid 10-digit mobile number.')->withInput();
        }
        if ($dup = \App\Support\Phone::owner($ten)) {
            return redirect()->back()->with('error', 'This number already belongs to ' . ($dup->name ?: 'a student') . ' (customer #' . $dup->id . '). Search it instead of adding it again.')->withInput();
        }

        try {
            $data = $request->all();
            $data['phone'] = $ten;
            $data['mobile'] = $ten;
            $data['organization_id'] = auth()->user()->organization_id;
            $data['role'] = 'user';
            $data['status'] = $request->status ?? 'active';

            if (($data['sibling_enrolled'] ?? '0') != '1') {
                $data['sibling_name'] = null;
                $data['sibling_age'] = null;
            }

            // Process Current Academic Details
            if ($request->filled('current_university')) {
                if (is_numeric($request->current_university)) {
                    $data['current_university_id'] = $request->current_university;
                    $data['current_university_text'] = null;
                } else {
                    $data['current_university_id'] = null;
                    $data['current_university_text'] = $request->current_university;
                }
            } else {
                $data['current_university_id'] = null;
                $data['current_university_text'] = null;
            }

            if ($request->filled('current_course')) {
                if (is_numeric($request->current_course)) {
                    $data['current_course_id'] = $request->current_course;
                    $data['current_course_text'] = null;
                } else {
                    $data['current_course_id'] = null;
                    $data['current_course_text'] = $request->current_course;
                }
            } else {
                $data['current_course_id'] = null;
                $data['current_course_text'] = null;
            }

            $data['current_course_type'] = $request->current_program_mode;
            $data['current_session'] = $request->current_session;

            // Process Program of Interest Mappings
            $data['program_level'] = $request->program_level_id;
            $data['school_type'] = $request->school_type;
            $data['interested_in_course'] = $request->course_input;
            $data['mode'] = $request->course_type;
            
            if ($request->filled('university_input')) {
                $data['interested_in_ids'] = [$request->university_input];
            } else {
                $data['interested_in_ids'] = null;
            }

            if ($request->filled('session_id')) {
                $data['session_ids'] = [$request->session_id];
            } else {
                $data['session_ids'] = null;
            }

            // Handle Image
            if ($request->hasFile('image')) {
                $file = $request->file('image');
                $fileName = time() . '-' . strtolower(preg_replace('/\s+/', '', $file->getClientOriginalName()));
                $file->move(public_path('customer_images'), $fileName);
                $data['image'] = 'customer_images/' . $fileName;
            }

            $customer = Customer::create($data);

            // Academic Details
            if ($request->has('academics')) {
                foreach ($request->academics as $exam => $details) {
                    if (!empty($details['board'])) {
                        \App\Models\CustomerAcademicDetail::create([
                            'user_id' => $customer->id,
                            'examination' => $exam,
                            'board_university' => $details['board'],
                            'school_college' => $details['college'],
                            'year' => $details['year'],
                            'percentage' => $details['percentage'],
                        ]);
                    }
                }
            }

            // Documents
            if ($request->hasFile('documents')) {
                foreach ($request->file('documents') as $type => $file) {
                    $fileName = time() . '-' . strtolower(preg_replace('/\s+/', '', $file->getClientOriginalName()));
                    $file->move(public_path('customer_docs'), $fileName);
                    $path = 'customer_docs/' . $fileName;
                    
                    \App\Models\CustomerDocument::create([
                        'user_id' => $customer->id,
                        'document_type' => $type,
                        'file_path' => $path,
                    ]);
                }
            }

            // Custom Fields
            if ($request->has('customer_fields')) {
                foreach ($request->customer_fields as $fieldId => $value) {
                    if (!is_null($value)) {
                        UserCustomerField::create([
                            'user_id' => $customer->id,
                            'customer_field_id' => $fieldId,
                            'value' => $value,
                        ]);
                    }
                }
            }

            return redirect()->route('admin.customers.main.index.index')->with('success', 'Customer created successfully');
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Error: ' . $e->getMessage())->withInput();
        }
    }

    public function edit($id)
    {
        $id = decrypt($id);
        $customer = Customer::findOrFail($id);
        $institutes = Institute::all();
        $categories = CustomerCategory::where('parent_id', 0)
            ->with('childrenRecursive')
            ->get();
        $fields = CustomerField::where('status', 'active')
            ->orderBy('sequence', 'asc')
            ->get();
        
        $fieldValues = UserCustomerField::where('user_id', $id)->pluck('value', 'customer_field_id')->toArray();
        $interested_ins = \App\Models\InterestedIn::where('status', 'active')->get();
        $sessions = \App\Models\CustomerSession::where(function($q) {
            $q->where('status', 1)->orWhere('status', 'active');
        })->get();

        $universities = \App\Models\Organisation::with('campuses')->where('status', 1)->get();
        $courses = \App\Models\Course::where('status', 1)->get();
        $program_levels = \App\Models\ProgramLevel::where('status', 1)->get();
        $program_types = \App\Models\ProgramType::where('status', 1)->get();
        $school_types = \App\Models\CampusTypeNew::where('status', 1)->get();
        $course_program_types = \Illuminate\Support\Facades\DB::table('course_program_type')->get();

        return view('admin.customers.edit', compact('customer', 'institutes', 'categories', 'fields', 'fieldValues', 'interested_ins', 'sessions', 'universities', 'courses', 'program_levels', 'program_types', 'school_types', 'course_program_types'));
    }

    public function update(Request $request, $id)
    {
        $id = decrypt($id);
        $customer = Customer::findOrFail($id);

        $validator = Validator::make($request->all(), [
            'name' => $request->from === 'calling_dashboard' ? 'nullable|string|max:255' : 'required|string|max:255',
            'phone' => $request->from === 'calling_dashboard' ? 'nullable' : 'required',
        ]);

        if ($validator->fails()) {
            return redirect()->back()->with('error', $validator->errors()->first())->withInput();
        }

        try {
            $data = $request->all();

            // When editing from calling dashboard, preserve original name, phone and email to prevent tampering
            if ($request->from === 'calling_dashboard') {
                $data['name'] = $customer->name;
                $data['phone'] = $customer->phone;
                $data['email'] = $customer->email;
            } else {
                // 28 Nov 2026: one phone format (10 digits) and never two students with the same number
                $ten = \App\Support\Phone::ten($data['phone'] ?? null);
                if (!$ten) {
                    return redirect()->back()->with('error', 'Please enter a valid 10-digit mobile number.')->withInput();
                }
                if ($dup = \App\Support\Phone::owner($ten, (int) $customer->id)) {
                    return redirect()->back()->with('error', 'This number already belongs to ' . ($dup->name ?: 'another student') . ' (customer #' . $dup->id . ').')->withInput();
                }
                $data['phone'] = $ten;
                $data['mobile'] = $ten;
            }

            if (($data['sibling_enrolled'] ?? '0') != '1') {
                $data['sibling_name'] = null;
                $data['sibling_age'] = null;
            }

            // Process Current Academic Details
            if ($request->filled('current_university')) {
                if (is_numeric($request->current_university)) {
                    $data['current_university_id'] = $request->current_university;
                    $data['current_university_text'] = null;
                } else {
                    $data['current_university_id'] = null;
                    $data['current_university_text'] = $request->current_university;
                }
            } else {
                $data['current_university_id'] = null;
                $data['current_university_text'] = null;
            }

            if ($request->filled('current_course')) {
                if (is_numeric($request->current_course)) {
                    $data['current_course_id'] = $request->current_course;
                    $data['current_course_text'] = null;
                } else {
                    $data['current_course_id'] = null;
                    $data['current_course_text'] = $request->current_course;
                }
            } else {
                $data['current_course_id'] = null;
                $data['current_course_text'] = null;
            }

            $data['current_course_type'] = $request->current_program_mode;
            $data['current_session'] = $request->current_session;

            // Process Program of Interest Mappings
            $data['program_level'] = $request->program_level_id;
            $data['school_type'] = $request->school_type;
            $data['interested_in_course'] = $request->course_input;
            $data['mode'] = $request->course_type;
            
            if ($request->filled('university_input')) {
                $data['interested_in_ids'] = [$request->university_input];
            } else {
                $data['interested_in_ids'] = null;
            }

            if ($request->filled('session_id')) {
                $data['session_ids'] = [$request->session_id];
            } else {
                $data['session_ids'] = null;
            }

            // Handle Profile Image
            if ($request->hasFile('image')) {
                if ($customer->image && file_exists(public_path($customer->image))) {
                    @unlink(public_path($customer->image));
                }
                $file = $request->file('image');
                $fileName = time() . '-' . strtolower(preg_replace('/\s+/', '', $file->getClientOriginalName()));
                $file->move(public_path('customer_images'), $fileName);
                $data['image'] = 'customer_images/' . $fileName;
            }

            $customer->update($data);

            // Academic Details
            if ($request->has('academics')) {
                foreach ($request->academics as $exam => $details) {
                    if (!empty($details['board'])) {
                        \App\Models\CustomerAcademicDetail::updateOrCreate(
                            ['user_id' => $customer->id, 'examination' => $exam],
                            [
                                'board_university' => $details['board'],
                                'school_college' => $details['college'],
                                'year' => $details['year'],
                                'percentage' => $details['percentage'],
                            ]
                        );
                    }
                }
            }

            // Documents
            if ($request->hasFile('documents')) {
                foreach ($request->file('documents') as $type => $file) {
                    $oldDoc = \App\Models\CustomerDocument::where('user_id', $customer->id)->where('document_type', $type)->first();
                    if ($oldDoc && file_exists(public_path($oldDoc->file_path))) {
                        @unlink(public_path($oldDoc->file_path));
                    }

                    $fileName = time() . '-' . strtolower(preg_replace('/\s+/', '', $file->getClientOriginalName()));
                    $file->move(public_path('customer_docs'), $fileName);
                    $path = 'customer_docs/' . $fileName;

                    \App\Models\CustomerDocument::updateOrCreate(
                        ['user_id' => $customer->id, 'document_type' => $type],
                        ['file_path' => $path]
                    );
                }
            }

            // Custom Fields
            if ($request->has('customer_fields')) {
                foreach ($request->customer_fields as $fieldId => $value) {
                    UserCustomerField::updateOrCreate(
                        ['user_id' => $customer->id, 'customer_field_id' => $fieldId],
                        ['value' => $value]
                    );
                }
            }

            if ($request->from === 'calling_dashboard') {
                return redirect()->route('admin.students-crm.calling-dashboard.index')->with('success', 'Student profile updated successfully');
            }
            return redirect()->route('admin.customers.main.index.index')->with('success', 'Customer updated successfully');
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Error: ' . $e->getMessage());
        }
    }

    public function getCategories(Request $request)
    {
        $parentId = $request->parent_id;
        $categories = CustomerCategory::where('parent_id', $parentId)
            ->where('status', 'active')
            ->get(['id', 'name']);

        return response()->json([
            'status' => 1,
            'data' => $categories,
        ]);
    }

    public function import(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'file' => 'required|mimes:xlsx,xls,csv',
            'category_id' => 'nullable|exists:customer_categories,id'
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        try {
            set_time_limit(0);
            ini_set('memory_limit', '-1');
            ignore_user_abort(true);
            \Illuminate\Support\Facades\DB::disableQueryLog();

            $organization_id = auth()->user()->organization_id;
            $default_category_id = $request->input('category_id');

            $import = new CustomerImport($organization_id, $default_category_id);
            Excel::import($import, $request->file('file'));

            $imported = $import->getImportedCount();
            $skipped = $import->getSkippedCount();

            $msg = "Successfully imported {$imported} student(s).";
            if ($skipped > 0) {
                $msg .= " ({$skipped} invalid/duplicate records skipped)";
            }

            return response()->json(['status' => 1, 'message' => $msg]);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => 'Import error: ' . $e->getMessage()]);
        }
    }

    public function downloadSample()
    {
        return Excel::download(new CustomerSampleExport, 'students_sample.xlsx');
    }
}
