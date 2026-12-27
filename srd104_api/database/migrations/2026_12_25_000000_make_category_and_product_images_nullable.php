<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('tblcategories', function (Blueprint $table) {
            $table->string('image')->nullable()->change();
        });

        Schema::table('tblproducts', function (Blueprint $table) {
            $table->string('ProductImage')->nullable()->change();
        });
    }

    public function down(): void
    {
        Schema::table('tblcategories', function (Blueprint $table) {
            $table->string('image')->nullable(false)->change();
        });

        Schema::table('tblproducts', function (Blueprint $table) {
            $table->string('ProductImage')->nullable(false)->change();
        });
    }
};
