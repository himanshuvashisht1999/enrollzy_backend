<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 5 Dec 2026: listing emails (invite to check + claim), their templates and opt-outs, chatbot log. Live: database/db_changes_2026_12_05_listing_invites_v2.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_05_listing_invites_v2.sql'));
        // the same statements as the live file, without its migrations row and check
        foreach (array_filter(array_map('trim', explode(";\n", str_replace("\r\n", "\n", $sql)))) as $statement) {
            $body = trim(preg_replace('/^--.*$/m', '', $statement));
            if ($body === '' || str_contains($body, '`migrations`') || str_starts_with($body, 'SELECT')) continue;
            DB::statement($body);
        }
    }

    public function down(): void
    {
        foreach (['chatbot_logs', 'listing_invite_templates', 'listing_invite_optouts', 'listing_invites'] as $t) {
            DB::statement("DROP TABLE IF EXISTS `$t`");
        }
    }
};
