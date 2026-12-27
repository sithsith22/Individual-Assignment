<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ProductController extends Controller
{
    public function index()
    {
        $products = Product::with('category')
            ->where('isDeleted', false)
            ->get();

        return response()->json([
            'success' => true,
            'data' => $products,
        ]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'ProductName' => 'required|string|max:100',
            'Description' => 'nullable|string',
            'category_id' => 'required|integer|exists:tblcategories,category_id',
            'Barcode' => 'nullable|string|max:100|unique:tblproducts,Barcode',
            'Expiredate' => 'nullable|date',
            'Qty' => 'required|integer|min:0',
            'UnitPriceIn' => 'required|numeric|min:0',
            'UnitPriceOut' => 'required|numeric|min:0',
            'ProductImage' => 'nullable|image|max:5120',
        ]);

        if ($request->hasFile('ProductImage')) {
            $data['ProductImage'] = $request->file('ProductImage')->store('products', 'public');
        }

        $product = Product::create($data);

        return response()->json([
            'success' => true,
            'message' => 'Product created successfully.',
            'data' => $product->load('category'),
        ], 201);
    }

    public function show(string $id)
    {
        $product = Product::with('category')
            ->where('isDeleted', false)
            ->find($id);

        if ($product === null) {
            return response()->json([
                'success' => false,
                'message' => 'Product not found.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $product,
        ]);
    }

    public function update(Request $request, string $id)
    {
        $product = Product::where('isDeleted', false)->find($id);
        if ($product === null) {
            return response()->json([
                'success' => false,
                'message' => 'Product not found.',
            ], 404);
        }

        $data = $request->validate([
            'ProductName' => 'sometimes|required|string|max:100',
            'Description' => 'sometimes|nullable|string',
            'category_id' => 'sometimes|required|integer|exists:tblcategories,category_id',
            'Barcode' => 'sometimes|nullable|string|max:100|unique:tblproducts,Barcode,'.$product->ProductID.',ProductID',
            'Expiredate' => 'sometimes|nullable|date',
            'Qty' => 'sometimes|required|integer|min:0',
            'UnitPriceIn' => 'sometimes|required|numeric|min:0',
            'UnitPriceOut' => 'sometimes|required|numeric|min:0',
            'ProductImage' => 'sometimes|nullable|image|max:5120',
        ]);

        $oldImage = $product->ProductImage;
        if ($request->hasFile('ProductImage')) {
            $data['ProductImage'] = $request->file('ProductImage')->store('products', 'public');
        }

        $product->update($data);
        if (isset($data['ProductImage']) && $oldImage) {
            Storage::disk('public')->delete($oldImage);
        }

        return response()->json([
            'success' => true,
            'message' => 'Product updated successfully.',
            'data' => $product->fresh()->load('category'),
        ]);
    }

    public function destroy(string $id)
    {
        $product = Product::where('isDeleted', false)->find($id);
        if ($product === null) {
            return response()->json([
                'success' => false,
                'message' => 'Product not found.',
            ], 404);
        }

        $product->update(['isDeleted' => true]);

        return response()->json([
            'success' => true,
            'message' => 'Product deleted successfully.',
        ]);
    }
}
