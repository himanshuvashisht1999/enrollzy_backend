<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Support\Chat\ChatBot;
use App\Support\Experts\Bridge;
use Illuminate\Http\Request;

/**
 * The website chatbot's answers (5 Dec 2026). Only the website may call it: signed like the expert-documents bridge
 * (App\Support\Experts\Bridge, key settings.expert_docs_key in the shared database), p = "chat:" + SHA-256 of the body,
 * so a signature can't be reused for another question. The website (enrollzy_frontend ChatController) limits each visitor.
 */
class ChatBridgeController extends Controller
{
    public function answer(Request $request)
    {
        $raw = (string) $request->getContent();
        abort_unless(Bridge::valid('POST', 'chat:' . hash('sha256', $raw), $request->query('e'), $request->query('s')), 404);
        $data = $request->validate([
            'q' => 'required|string|max:600',
            'history' => 'nullable|array|max:8',
            'history.*.role' => 'required|in:user,bot',
            'history.*.text' => 'required|string|max:2000',
            'page' => 'nullable|string|max:400',
        ]);
        @set_time_limit(60);
        return response()->json(ChatBot::answer($data['q'], $data['history'] ?? [], $data['page'] ?? null));
    }
}
