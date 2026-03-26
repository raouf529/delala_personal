<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Services\ProductService;
use Cloudinary\Configuration\Configuration;
use Cloudinary\Api\Upload\UploadApi;
use Cloudinary\Api\Admin\AdminApi;

class ProductController extends Controller
{
    protected $productService;

    public function __construct(ProductService $productService)
    {
        $this->productService = $productService;
    }

    /**
     * Display a listing of all products
     */
    public function index()
    {
        try {
            $products = $this->productService->getAllProducts();
            
            return response()->json([
                'data' => $products
            ], 200);
        } catch (\Exception $e) {
            \Log::error('Failed to fetch products', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Failed to fetch products',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Store a newly created product (Handles Cloudinary Upload)
     */
    public function store(Request $request)
    {
        $validatedData = $request->validate([
            'name'        => 'required|string|max:255',
            'price'       => 'required|numeric',
            'description' => 'required|string',
            'images'      => 'required|array',
            'images.*'    => 'image|max:5120',
            'category_id' => 'nullable|string',
            'condition'   => 'nullable|string',
        ]);

        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'message' => 'Unauthorized'
                ], 401);
            }

            $productId = 'prod_' . uniqid();
            $imageUrls = [];

            // Upload each image to Cloudinary one by one
            if ($request->hasFile('images')) {
                foreach ($request->file('images') as $file) {
                    try {
                        $uploadedFileUrl = $this->productService->uploadImageToCloudinary($file, $productId);
                        $imageUrls[] = $uploadedFileUrl;
                    } catch (\Throwable $e) {
                        \Log::error('Cloudinary upload failed, using local storage', [
                            'error' => $e->getMessage()
                        ]);
                        // Fallback to local storage
                        $path = $file->store('products', 'public');
                        $uploadedFileUrl = asset('storage/' . $path);
                        $imageUrls[] = $uploadedFileUrl;
                    }
                }
            }

            $productData = [
                'id'          => $productId,
                'name'        => $validatedData['name'],
                'price'       => (float)$validatedData['price'],
                'description' => $validatedData['description'],
                'images'      => $imageUrls,
                'category_id' => $validatedData['category_id'] ?? null,
                'condition'   => $validatedData['condition'] ?? null,
                'owner_id'    => (int)$user->user_id,
                'created_at'  => now()->toDateTimeString(),
                'updated_at'  => now()->toDateTimeString(),
            ];

            $created = $this->productService->createProduct($productId, $productData);

            if (!$created) {
                throw new \Exception('Failed to create product');
            }

            return response()->json([
                'message' => 'Product published successfully',
                'data'    => $productData
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation failed', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Validation failed',
                'errors' => $e->errors()
            ], 422);
        } catch (\Throwable $e) {
            \Log::error('Product creation failed', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Upload failed',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Display the specified product
     */
    public function show($id)
    {
        try {
            $product = $this->productService->getProductById($id);

            if (!$product) {
                return response()->json([
                    'message' => 'Product not found'
                ], 404);
            }

            return response()->json([
                'data' => $product
            ], 200);
        } catch (\Exception $e) {
            \Log::error('Failed to fetch product', [
                'product_id' => $id,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Failed to fetch product',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Update the specified product (Handles Image Replacement)
     */
    public function update(Request $request, $id)
    {
        $validatedData = $request->validate([
            'name'        => 'nullable|string|max:255',
            'price'       => 'nullable|numeric',
            'description' => 'nullable|string',
            'images'      => 'nullable|array',
            'images.*'    => 'image|max:5120',
            'category_id' => 'nullable|string',
            'condition'   => 'nullable|string',
        ]);

        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'message' => 'Unauthorized'
                ], 401);
            }

            $product = $this->productService->getProductById($id);

            if (!$product) {
                return response()->json([
                    'message' => 'Product not found'
                ], 404);
            }

            // Security Check
            if (!isset($product['owner_id']) || $product['owner_id'] != $user->user_id) {
                return response()->json([
                    'message' => 'Unauthorized: You do not own this product'
                ], 403);
            }

            $updateData = [];

            // Handle new image uploads
            if ($request->hasFile('images')) {
                $imageUrls = [];
                
                foreach ($request->file('images') as $file) {
                    try {
                        $uploadedFileUrl = $this->productService->uploadImageToCloudinary($file, $id);
                        $imageUrls[] = $uploadedFileUrl;
                    } catch (\Throwable $e) {
                        \Log::error('Cloudinary upload failed, using local storage', [
                            'error' => $e->getMessage()
                        ]);
                        $path = $file->store('products', 'public');
                        $uploadedFileUrl = asset('storage/' . $path);
                        $imageUrls[] = $uploadedFileUrl;
                    }
                }

                // Delete old images from Cloudinary
                if (isset($product['images']) && is_array($product['images'])) {
                    foreach ($product['images'] as $oldImageUrl) {
                        $this->productService->deleteImageFromCloudinary($oldImageUrl);
                    }
                }

                $updateData['images'] = $imageUrls;
            }

            // Update other fields
            if (isset($validatedData['name'])) {
                $updateData['name'] = $validatedData['name'];
            }
            if (isset($validatedData['price'])) {
                $updateData['price'] = (float)$validatedData['price'];
            }
            if (isset($validatedData['description'])) {
                $updateData['description'] = $validatedData['description'];
            }
            if (isset($validatedData['category_id'])) {
                $updateData['category_id'] = $validatedData['category_id'];
            }
            if (isset($validatedData['condition'])) {
                $updateData['condition'] = $validatedData['condition'];
            }

            $updateData['updated_at'] = now()->toDateTimeString();

            $isUpdated = $this->productService->updateProduct($id, $updateData);

            if ($isUpdated) {
                $updatedProduct = $this->productService->getProductById($id);
                return response()->json([
                    'message' => 'Product updated successfully',
                    'data'    => $updatedProduct
                ], 200);
            }

            return response()->json([
                'message' => 'Failed to update product'
            ], 500);

        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation failed', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Validation failed',
                'errors' => $e->errors()
            ], 422);
        } catch (\Throwable $e) {
            \Log::error('Product update failed', [
                'product_id' => $id,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Update failed',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Remove the specified product
     */
    public function destroy(Request $request, $id)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'message' => 'Unauthorized'
                ], 401);
            }

            $product = $this->productService->getProductById($id);

            if (!$product) {
                return response()->json([
                    'message' => 'Product not found'
                ], 404);
            }

            // Security Check
            if (!isset($product['owner_id']) || $product['owner_id'] != $user->user_id) {
                return response()->json([
                    'message' => 'Unauthorized: You do not own this product'
                ], 403);
            }

            // Delete images from Cloudinary
            if (isset($product['images']) && is_array($product['images'])) {
                foreach ($product['images'] as $imageUrl) {
                    $this->productService->deleteImageFromCloudinary($imageUrl);
                }
            }

            $isDeleted = $this->productService->deleteProduct($id);

            if ($isDeleted) {
                return response()->json([
                    'message' => 'Product deleted successfully'
                ], 200);
            }

            return response()->json([
                'message' => 'Failed to delete product'
            ], 500);

        } catch (\Exception $e) {
            \Log::error('Product deletion failed', [
                'product_id' => $id,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Failed to delete product',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get user products
     */
    public function getUserProducts(Request $request)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'message' => 'Unauthorized'
                ], 401);
            }

            $userId = (int)$user->user_id;
            $products = $this->productService->getProductsByUserId($userId);
            
            return response()->json([
                'data' => $products
            ], 200);
        } catch (\Exception $e) {
            \Log::error('Failed to fetch user products', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Failed to fetch user products',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}