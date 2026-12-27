<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('tblproducts', function (Blueprint $table) {
            $table->id('ProductID');
            $table->string('ProductName', 100);
            $table->string('Description')->nullable();
            $table->unsignedBigInteger('category_id');
            $table->string('Barcode', 100)->nullable()->unique();
            $table->date('Expiredate')->nullable();
            $table->integer('Qty')->default(0);
            $table->decimal('UnitPriceIn', 10, 2)->default(0);
            $table->decimal('UnitPriceOut', 10, 2)->default(0);
            $table->string('ProductImage');
            $table->boolean('isDeleted')->default(false);

            //Foreign Key
            $table->foreign('category_id')
            ->references('category_id')
            ->on('tblcategories')
            ->onDelete('restrict');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('tblproducts');
    }
};
