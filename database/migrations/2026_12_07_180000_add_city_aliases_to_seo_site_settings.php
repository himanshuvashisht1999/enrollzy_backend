<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** 7 Dec 2026: SEO > Robots & Sitemap > "City nicknames" - {city} in Page SEO says "Tiruchirappalli (Trichy)". */
return new class extends Migration
{
    public const LIST = "# 7 Dec 2026: official name = name people also search (both directions work)
Bengaluru = Bangalore
Mysuru = Mysore
Mangaluru = Mangalore
Belagavi = Belgaum
Hubballi = Hubli
Kalaburagi = Gulbarga
Vijayapura = Bijapur
Gurugram = Gurgaon
Prayagraj = Allahabad
Puducherry = Pondicherry
Thiruvananthapuram = Trivandrum
Kochi = Cochin
Kozhikode = Calicut
Thrissur = Trichur
Tiruchirappalli = Trichy
Thoothukudi = Tuticorin
Visakhapatnam = Vizag
Vadodara = Baroda";

    public function up(): void
    {
        if (!Schema::hasColumn('seo_site_settings', 'city_aliases')) {
            Schema::table('seo_site_settings', function (Blueprint $table) {
                $table->text('city_aliases')->nullable()->after('noindex_urls');
            });
        }
        DB::table('seo_site_settings')->where(fn ($q) => $q->whereNull('city_aliases')->orWhere('city_aliases', ''))->update(['city_aliases' => self::LIST, 'updated_at' => now()]);
    }

    public function down(): void
    {
        if (Schema::hasColumn('seo_site_settings', 'city_aliases')) {
            Schema::table('seo_site_settings', fn (Blueprint $table) => $table->dropColumn('city_aliases'));
        }
    }
};
