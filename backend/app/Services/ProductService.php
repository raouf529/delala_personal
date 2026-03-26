<?php

namespace App\Services;

use Cloudinary\Configuration\Configuration;
use Cloudinary\Api\Upload\UploadApi;
use Cloudinary\Api\Admin\AdminApi;

class ProductService
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    /**
     * Get all products
     */
    public function getAllProducts()
    {
        try {
            \Log::info('Getting all products from Firestore');

            $products = $this->firestoreService->getAllDocuments('products');

            \Log::info('Products retrieved', ['count' => count($products)]);

            return $products;
        } catch (\Exception $e) {
            \Log::error("Error getting all products", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return [];
        }
    }

    /**
     * Get product by ID
     */
    public function getProductById($productId)
    {
        try {
            \Log::info('Getting product by ID', ['product_id' => $productId]);

            $product = $this->firestoreService->getDocument('products', $productId);

            return $product;
        } catch (\Exception $e) {
            \Log::error("Error getting product", [
                'product_id' => $productId,
                'error' => $e->getMessage()
            ]);
            return null;
        }
    }

    /**
     * Get products by user ID
     */
    public function getProductsByUserId($userId)
    {
        try {
            \Log::info('Getting products by user ID', ['user_id' => $userId]);

            $products = $this->firestoreService->queryDocuments(
                'products',
                'owner_id',
                'EQUAL',
                (int)$userId
            );

            \Log::info('User products retrieved', ['count' => count($products)]);

            return $products;
        } catch (\Exception $e) {
            \Log::error("Error getting user products", [
                'user_id' => $userId,
                'error' => $e->getMessage()
            ]);
            return [];
        }
    }

    /**
     * Create product
     */
    public function createProduct($productId, $productData)
    {
        try {
            \Log::info('Creating product', ['product_id' => $productId]);

            $result = $this->firestoreService->setDocument('products', $productId, $productData);

            \Log::info('Product created', ['success' => $result]);

            return $result;
        } catch (\Exception $e) {
            \Log::error("Error creating product", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return false;
        }
    }

    /**
     * Update product
     */
    public function updateProduct($productId, $updateData)
    {
        try {
            \Log::info('Updating product', ['product_id' => $productId]);

            $result = $this->firestoreService->updateDocument('products', $productId, $updateData);

            \Log::info('Product updated', ['success' => $result]);

            return $result;
        } catch (\Exception $e) {
            \Log::error("Error updating product", [
                'product_id' => $productId,
                'error' => $e->getMessage()
            ]);
            return false;
        }
    }

    /**
     * Delete product
     */
    public function deleteProduct($productId)
    {
        try {
            \Log::info('Deleting product', ['product_id' => $productId]);

            $result = $this->firestoreService->deleteDocument('products', $productId);

            \Log::info('Product deleted', ['success' => $result]);

            return $result;
        } catch (\Exception $e) {
            \Log::error("Error deleting product", [
                'product_id' => $productId,
                'error' => $e->getMessage()
            ]);
            return false;
        }
    }

    /**
     * Upload image to Cloudinary
     */
    public function uploadImageToCloudinary($file, $productId)
    {
        try {
            // Configure Cloudinary
            Configuration::instance([
                'cloud' => [
                    'cloud_name' => env('CLOUDINARY_CLOUD_NAME'),
                    'api_key' => env('CLOUDINARY_API_KEY'),
                    'api_secret' => env('CLOUDINARY_API_SECRET'),
                ],
                'url' => [
                    'secure' => true
                ]
            ]);
            
            // Upload file to Cloudinary
            $uploadResult = (new UploadApi())->upload($file->getRealPath(), [
                'folder' => 'products',
                'public_id' => 'product_' . $productId . '_' . uniqid(),
                'overwrite' => true,
                'resource_type' => 'image'
            ]);
            
            // Get the secure URL
            $imageUrl = $uploadResult['secure_url'];

            \Log::info('Image uploaded to Cloudinary', [
                'product_id' => $productId,
                'url' => $imageUrl,
            ]);

            return $imageUrl;
        } catch (\Exception $e) {
            \Log::error('Failed to upload image to Cloudinary', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            throw $e;
        }
    }

    /**
     * Delete image from Cloudinary
     */
    public function deleteImageFromCloudinary($imageUrl)
    {
        if (strpos($imageUrl, 'cloudinary.com') !== false) {
            try {
                // Configure Cloudinary
                Configuration::instance([
                    'cloud' => [
                        'cloud_name' => env('CLOUDINARY_CLOUD_NAME'),
                        'api_key' => env('CLOUDINARY_API_KEY'),
                        'api_secret' => env('CLOUDINARY_API_SECRET'),
                    ],
                    'url' => [
                        'secure' => true
                    ]
                ]);

                // Extract public_id from Cloudinary URL
                preg_match('/\/products\/([^\.]+)/', $imageUrl, $matches);
                if (!empty($matches[1])) {
                    $publicId = 'products/' . $matches[1];
                    (new AdminApi())->deleteAssets([$publicId]);
                    \Log::info('Product image deleted from Cloudinary', ['public_id' => $publicId]);
                }
            } catch (\Exception $e) {
                \Log::warning('Failed to delete product image from Cloudinary', [
                    'error' => $e->getMessage()
                ]);
            }
        }
    }
}