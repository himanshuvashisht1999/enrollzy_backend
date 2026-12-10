<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/** Community > Rules: the numbered rules shown beside the questions on Ask Enrollzy (settings.community_rules, JSON). */
class CommunityRuleController extends Controller
{
    public const MAX = 10;

    public function edit()
    {
        $rules = json_decode((string) DB::table('settings')->value('community_rules'), true) ?: [];
        return view('admin.community.rules.edit', ['rules' => $rules, 'max' => self::MAX]);
    }

    public function update(Request $request)
    {
        $request->validate([
            'title' => 'array|max:' . self::MAX,
            'title.*' => 'nullable|string|max:150',
            'body' => 'array|max:' . self::MAX,
            'body.*' => 'nullable|string|max:600',
        ]);
        $rules = [];
        foreach ((array) $request->input('title', []) as $i => $title) {
            $title = trim((string) $title);
            if ($title === '') continue;
            $rules[] = ['title' => $title, 'body' => trim((string) ($request->input('body')[$i] ?? ''))];
        }
        if (!$rules) return back()->withErrors(['title' => 'Keep at least one rule.'])->withInput();

        $json = json_encode($rules, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        DB::table('settings')->exists()
            ? DB::table('settings')->orderBy('id')->limit(1)->update(['community_rules' => $json, 'updated_at' => now()])
            : DB::table('settings')->insert(['community_rules' => $json, 'created_at' => now(), 'updated_at' => now()]);

        return redirect()->route('admin.community-rules.edit')->with('success', 'Rules saved. They show on Ask Enrollzy straight away.');
    }
}
