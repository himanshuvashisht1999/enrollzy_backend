<?php

namespace App\Http\Controllers\Admin\WorkManagement;

use App\Http\Controllers\Controller;
use App\Models\TaskComment;
use App\Models\Tasks;
use App\Models\TaskActivityLog;
use App\Support\WorkManagement\WorkAccess;
use Illuminate\Http\Request;

class TaskCommentController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'task_id' => 'required',
            'comment' => 'required|string',
        ]);

        // only on a task this person may see
        $task = WorkAccess::task($request->task_id);
        $parentId = null;
        if ($request->filled('parent_comment_id')) {
            $parentId = TaskComment::where('task_id', $task->id)->whereKey((int) $request->parent_comment_id)->value('id');
        }

        $uploadedPaths = [];
        $skipped = 0;

        // Collect all uploaded photos/documents
        $allFiles = [];
        if ($request->hasFile('photos')) {
            $photoFiles = $request->file('photos');
            $allFiles = array_merge($allFiles, is_array($photoFiles) ? $photoFiles : [$photoFiles]);
        }
        if ($request->hasFile('documents')) {
            $docFiles = $request->file('documents');
            $allFiles = array_merge($allFiles, is_array($docFiles) ? $docFiles : [$docFiles]);
        }
        if ($request->hasFile('attachments')) {
            $attFiles = $request->file('attachments');
            $allFiles = array_merge($allFiles, is_array($attFiles) ? $attFiles : [$attFiles]);
        }

        foreach ($allFiles as $file) {
            $saved = WorkAccess::store($file, 'uploads/tasks/comments');
            if ($saved) $uploadedPaths[] = $saved['path']; else $skipped++;
        }

        $docsValue = null;
        if (count($uploadedPaths) === 1) {
            $docsValue = $uploadedPaths[0];
        } elseif (count($uploadedPaths) > 1) {
            $docsValue = json_encode($uploadedPaths);
        }

        $comment = TaskComment::create([
            'task_id' => $task->id,
            'user_id' => auth()->id(),
            'comment' => $request->comment,
            'documents' => $docsValue,
            'parent_comment_id' => $parentId,
        ]);

        if ($task) {
            $fileNote = count($uploadedPaths) > 0 ? " with " . count($uploadedPaths) . " photo(s)/file(s)" : "";
            TaskActivityLog::log(
                'comment_added',
                "Update/Comment posted on task{$fileNote} by " . auth()->user()->name,
                $task->id,
                $task->project_id,
                $task->milestone
            );
        }

        \App\Support\WorkManagement\WorkNotify::commented($task, (string) $request->comment);

        return redirect()->back()->with('success', 'Update / Comment posted successfully.' . WorkAccess::skippedNote($skipped));
    }
}
