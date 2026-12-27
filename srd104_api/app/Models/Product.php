<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    protected $table = 'tblproducts';
    protected $primaryKey = 'ProductID';
    protected $fillable = [
        'ProductName',
        'Description',
        'category_id',
        'Barcode',
        'Expiredate',
        'Qty',
        'UnitPriceIn',
        'UnitPriceOut',
        'ProductImage',
        'isDeleted'
    ];
    public $timestamps = false;
    public function category(){
        return $this -> belongsTo(Category::class, 'category_id', 'category_id');
    }
}
