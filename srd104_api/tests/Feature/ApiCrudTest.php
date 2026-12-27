<?php

namespace Tests\Feature;

use App\Models\Category;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class ApiCrudTest extends TestCase
{
    use RefreshDatabase;

    public function test_category_crud_and_image_upload(): void
    {
        Storage::fake('public');

        $created = $this->postJson('/api/categories', [
            'category_name' => 'Drinks',
            'description' => 'Cold drinks',
            'image' => UploadedFile::fake()->image('category.jpg'),
        ])->assertCreated()
            ->assertJsonPath('success', true);

        $id = $created->json('data.category_id');
        Storage::disk('public')->assertExists($created->json('data.image'));

        $this->getJson('/api/categories')
            ->assertOk()
            ->assertJsonPath('data.0.category_id', $id);

        $this->getJson("/api/categories/{$id}")
            ->assertOk()
            ->assertJsonPath('data.category_name', 'Drinks');

        $this->putJson("/api/categories/{$id}", [
            'category_name' => 'Beverages',
            'description' => 'Updated',
        ])->assertOk()
            ->assertJsonPath('data.category_name', 'Beverages');

        $this->deleteJson("/api/categories/{$id}")
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->getJson("/api/categories/{$id}")->assertNotFound();
    }

    public function test_product_crud_and_image_upload(): void
    {
        Storage::fake('public');
        $category = Category::create(['category_name' => 'Food']);

        $created = $this->postJson('/api/products', [
            'ProductName' => 'Rice',
            'Description' => 'Long grain',
            'category_id' => $category->category_id,
            'Barcode' => 'RICE-1',
            'Qty' => 10,
            'UnitPriceIn' => 2.5,
            'UnitPriceOut' => 3.75,
            'ProductImage' => UploadedFile::fake()->image('rice.jpg'),
        ])->assertCreated()
            ->assertJsonPath('success', true);

        $id = $created->json('data.ProductID');
        Storage::disk('public')->assertExists($created->json('data.ProductImage'));

        $this->getJson('/api/products')
            ->assertOk()
            ->assertJsonPath('data.0.ProductID', $id);

        $this->getJson("/api/products/{$id}")
            ->assertOk()
            ->assertJsonPath('data.ProductName', 'Rice');

        $this->putJson("/api/products/{$id}", [
            'ProductName' => 'Brown Rice',
            'Qty' => 12,
        ])->assertOk()
            ->assertJsonPath('data.ProductName', 'Brown Rice')
            ->assertJsonPath('data.Qty', 12);

        $this->deleteJson("/api/products/{$id}")
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->getJson('/api/products')->assertOk()->assertJsonPath('data', []);
        $this->getJson("/api/products/{$id}")->assertNotFound();
    }

    public function test_category_and_product_validation_returns_json_errors(): void
    {
        $this->postJson('/api/categories', [])
            ->assertUnprocessable()
            ->assertJsonPath('message', 'The category name field is required.');

        $this->postJson('/api/products', [])
            ->assertUnprocessable()
            ->assertJsonStructure(['message', 'errors']);
    }
}
