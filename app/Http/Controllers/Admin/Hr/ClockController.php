<?php

namespace App\Http\Controllers\Admin\Hr;

use Carbon\Carbon;
use App\Models\Breaks;
use App\Models\Attendance;
use App\Models\Tasks;
use App\Models\TaskComment;
use App\Services\WorkManagement\WorkHierarchyService;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ClockController extends Controller
{
    public function checkInAttendance(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'work_from' => 'required',
            'image_data' => 'nullable', // Camera capture
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        $user = Auth::user();
        // 1 Dec 2026: with the office check on, laptops punch in only from the office internet (or not at all); field staff anywhere
        if (\App\Support\Attendance\OfficeCheck::enabled() && !\App\Support\Attendance\OfficeCheck::mayPunchAnywhere($user)
            && \App\Support\Attendance\OfficeCheck::webRule() === 'off') {
            return response()->json(['status' => 0, 'message' => 'Punch in from the Enrollzy Calling app at the office.']);
        }

        $check_in_image = null;
        if ($request->image_data) {
            $image = $request->image_data;
            $image = str_replace('data:image/jpeg;base64,', '', $image);
            $image = str_replace(' ', '+', $image);
            $imageName = 'punch_in_' . time() . '_' . Auth::id() . '.jpg';
            Storage::disk('public')->put('attendance/' . $imageName, base64_decode($image));
            $check_in_image = 'attendance/' . $imageName;
        }

        try {
            // 1 Dec 2026: shared punch logic (recurring tasks, one open punch, office check) - App\Support\Attendance\Punch
            [$ok, $msg, $result] = \App\Support\Attendance\Punch::in($user, [
                'work_from' => $request->work_from, 'comment' => $request->comment, 'check_in_image' => $check_in_image,
            ], [], $request->ip(), 'web');
            if (!$ok) {
                if ($check_in_image) Storage::disk('public')->delete($check_in_image);
                return response()->json(['status' => 0, 'message' => $msg]);
            }
            return response()->json(['status' => 1, 'message' => 'Checked IN successfully', 'attendance_id' => $result->id]);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => 'Error: ' . $e->getMessage()]);
        }
    }

    public function startBreakTime(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'break_for' => 'required',
            'attendance_id' => 'required|exists:attendance,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        // 1 Dec 2026: only on your own open attendance, one break at a time
        if (!Attendance::where('id', $request->attendance_id)->where('staff_id', Auth::id())->whereNull('check_out')->exists()) {
            return response()->json(['status' => 0, 'message' => 'This is not your attendance record.']);
        }
        if (Breaks::where('attendance_id', $request->attendance_id)->whereNull('end')->exists()) {
            return response()->json(['status' => 0, 'message' => 'A break is already running.']);
        }

        $data = [
            'staff_id' => Auth::id(),
            'attendance_id' => $request->attendance_id,
            'start' => date('Y-m-d H:i:s'),
            'type' => $request->break_for,
        ];

        try {
            $result = Breaks::create($data);
            return response()->json(['status' => 1, 'message' => 'Break started successfully', 'break_id' => $result->id]);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => 'Error: ' . $e->getMessage()]);
        }
    }

    public function endLunchBreak(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'attendance_id' => 'required|exists:attendance,id',
            'break_id' => 'required|exists:breaks,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        $break = Breaks::find($request->break_id);
        // 1 Dec 2026: only your own break
        if (!$break || !Attendance::where('id', $break->attendance_id)->where('staff_id', Auth::id())->exists()) {
            return response()->json(['status' => 0, 'message' => 'This is not your break.']);
        }
        $startTime = Carbon::parse($break->start);
        $now = Carbon::now();
        $durationInMinutes = abs($now->diffInMinutes($startTime));

        try {
            $break->update([
                'end' => date('Y-m-d H:i:s'),
                'lunch_was' => $request->lunch_was,
                'reason' => $request->reason,
                'duration' => $durationInMinutes,
            ]);
            return response()->json(['status' => 1, 'message' => 'Break ended successfully']);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => 'Error: ' . $e->getMessage()]);
        }
    }

    public function checkOutAttendance(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'attendance_id' => 'required|exists:attendance,id',
            'image_data' => 'nullable', // Camera capture
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        $user = Auth::user();
        $authuser = $user->id;
        $attend = Attendance::find($request->attendance_id);
        // 1 Dec 2026: only your own record (before, any attendance id could be punched out)
        if (!$attend || (int) $attend->staff_id !== (int) $authuser) {
            return response()->json(['status' => 0, 'message' => 'This is not your attendance record.']);
        }

        $check_out_image = null;
        if ($request->image_data) {
            $image = $request->image_data;
            $image = str_replace('data:image/jpeg;base64,', '', $image);
            $image = str_replace(' ', '+', $image);
            $imageName = 'punch_out_' . time() . '_' . $authuser . '.jpg';
            Storage::disk('public')->put('attendance/' . $imageName, base64_decode($image));
            $check_out_image = 'attendance/' . $imageName;
        }

        try {
            // shared punch-out rules (daily task update, open break): App\Support\Attendance\Punch
            $r = \App\Support\Attendance\Punch::out($user, $attend, ['comment' => $request->comment, 'check_out_image' => $check_out_image], [], $request->ip(), 'web');
            [$ok, $msg] = $r;
            if (!$ok && $check_out_image) Storage::disk('public')->delete($check_out_image);
            // open tasks still to report today (the page lists them with links)
            return response()->json(['status' => $ok ? 1 : 0, 'message' => $msg, 'open_tasks' => $r[2] ?? []]);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => 'Error: ' . $e->getMessage()]);
        }
    }
}
