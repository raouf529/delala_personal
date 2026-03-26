<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Google\Auth\Credentials\ServiceAccountCredentials;

class FirestoreService
{
    protected $projectId;
    protected $credentialsPath;
    protected $enabled = false;
    protected $accessToken = null;

    public function __construct()
    {
        try {
            \Log::info('FirestoreService constructor called');
            
            $this->credentialsPath = storage_path('firebase/firebase_credentials.json');
            \Log::info('Checking credentials path', ['path' => $this->credentialsPath]);
            
            if (!file_exists($this->credentialsPath)) {
                \Log::warning('Firebase credentials file not found', ['path' => $this->credentialsPath]);
                $this->enabled = false;
                return;
            }
            
            \Log::info('Credentials file found, reading project_id');
            
            // Read project_id from credentials file
            $credentials = json_decode(file_get_contents($this->credentialsPath), true);
            $this->projectId = $credentials['project_id'] ?? null;
            
            if (!$this->projectId) {
                \Log::error('project_id not found in credentials file');
                $this->enabled = false;
                return;
            }
            
            $this->enabled = true;
            
            \Log::info('Firebase Firestore initialized successfully (HTTP mode)', [
                'enabled' => $this->enabled,
                'project_id' => $this->projectId
            ]);
            
        } catch (\Throwable $e) {
            \Log::error('Failed to initialize Firebase Firestore', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            $this->enabled = false;
        }
    }

    public function isEnabled(): bool
    {
        \Log::info('isEnabled called', ['enabled' => $this->enabled]);
        return $this->enabled;
    }

    /**
     * Get access token for Firestore API
     */
    protected function getAccessToken(): ?string
    {
        try {
            if ($this->accessToken) {
                return $this->accessToken;
            }

            $credentials = new ServiceAccountCredentials(
                'https://www.googleapis.com/auth/datastore',
                json_decode(file_get_contents($this->credentialsPath), true)
            );
            
            $token = $credentials->fetchAuthToken();
            $this->accessToken = $token['access_token'] ?? null;
            
            return $this->accessToken;
        } catch (\Throwable $e) {
            \Log::error('Failed to get access token', ['error' => $e->getMessage()]);
            return null;
        }
    }

    /**
     * Set a document in Firestore using REST API
     */
    public function setDocument(string $collection, string $documentId, array $data): bool
    {
        try {
            \Log::info('Setting document via REST API', [
                'collection' => $collection,
                'document' => $documentId
            ]);

            $token = $this->getAccessToken();
            if (!$token) {
                \Log::error('Failed to get access token');
                return false;
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents/{$collection}/{$documentId}";
            
            // Convert data to Firestore format
            $firestoreData = $this->convertToFirestoreFormat($data);
            
            \Log::info('Making HTTP request to Firestore', ['url' => $url]);

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $token,
                'Content-Type' => 'application/json',
            ])->patch($url, [
                'fields' => $firestoreData
            ]);

            if ($response->successful()) {
                \Log::info('Document set successfully via REST API');
                return true;
            }

            \Log::error('Failed to set document', [
                'status' => $response->status(),
                'body' => $response->body()
            ]);
            
            return false;

        } catch (\Throwable $e) {
            \Log::error('Error setting document', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return false;
        }
    }

    /**
     * Get a document from Firestore using REST API
     */
    public function getDocument(string $collection, string $documentId): ?array
    {
        try {
            $token = $this->getAccessToken();
            if (!$token) {
                return null;
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents/{$collection}/{$documentId}";

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $token,
            ])->get($url);

            if ($response->successful()) {
                $data = $response->json();
                $converted = $this->convertFromFirestoreFormat($data['fields'] ?? []);
                // Add document ID to the response
                $converted['id'] = $documentId;
                return $converted;
            }

            return null;

        } catch (\Throwable $e) {
            \Log::error('Error getting document', ['error' => $e->getMessage()]);
            return null;
        }
    }

    /**
     * Get all documents from a collection using REST API
     */
    public function getAllDocuments(string $collection): array
    {
        if (!$this->enabled) {
            return [];
        }

        try {
            $token = $this->getAccessToken();
            if (!$token) {
                return [];
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents/{$collection}";

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $token,
            ])->get($url);

            if ($response->successful()) {
                $data = $response->json();
                $documents = [];

                if (isset($data['documents'])) {
                    foreach ($data['documents'] as $doc) {
                        if (isset($doc['fields'])) {
                            $converted = $this->convertFromFirestoreFormat($doc['fields']);
                            // Extract document ID from the name field (format: projects/xxx/databases/(default)/documents/collection/docId)
                            if (isset($doc['name'])) {
                                $nameParts = explode('/', $doc['name']);
                                $docId = end($nameParts);
                                $converted['id'] = $docId;
                            }
                            $documents[] = $converted;
                        }
                    }
                }

                return $documents;
            }

            return [];

        } catch (\Throwable $e) {
            \Log::error('Error getting all documents', [
                'collection' => $collection,
                'error' => $e->getMessage()
            ]);
            return [];
        }
    }

    /**
 * Query documents by field value
 */
public function queryDocuments(string $collection, string $field, string $operator, $value, int $limit = null): array
{
    try {
        \Log::info('Querying documents', [
            'collection' => $collection,
            'field' => $field,
            'operator' => $operator,
            'value' => $value,
            'value_type' => gettype($value),
            'limit' => $limit
        ]);

        $token = $this->getAccessToken();
        if (!$token) {
            return [];
        }

        $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents:runQuery";

        $query = [
            'structuredQuery' => [
                'from' => [['collectionId' => $collection]],
                'where' => [
                    'fieldFilter' => [
                        'field' => ['fieldPath' => $field],
                        'op' => $operator,
                        'value' => $this->convertValue($value)
                    ]
                ]
            ]
        ];

        // Only add limit if specified
        if ($limit !== null) {
            $query['structuredQuery']['limit'] = $limit;
        }

        $response = Http::withHeaders([
            'Authorization' => 'Bearer ' . $token,
            'Content-Type' => 'application/json',
        ])->post($url, $query);

        if ($response->successful()) {
            $results = $response->json();
            
            \Log::info('Query response', [
                'results_count' => count($results),
                'has_documents' => isset($results[0]['document'])
            ]);

            if (empty($results) || !isset($results[0]['document'])) {
                return [];
            }

            $documents = [];
            foreach ($results as $result) {
                if (isset($result['document']['fields'])) {
                    $converted = $this->convertFromFirestoreFormat($result['document']['fields']);
                    // Extract document ID from the name field
                    if (isset($result['document']['name'])) {
                        $nameParts = explode('/', $result['document']['name']);
                        $docId = end($nameParts);
                        $converted['id'] = $docId;
                    }
                    $documents[] = $converted;
                }
            }
            
            \Log::info('Processed documents', ['count' => count($documents)]);
            
            return $documents;
        }

        \Log::error('Query failed', [
            'status' => $response->status(),
            'body' => $response->body()
        ]);

        return [];

    } catch (\Throwable $e) {
        \Log::error('Error querying documents', [
            'error' => $e->getMessage(),
            'trace' => $e->getTraceAsString()
        ]);
        return [];
    }
    }

    /**
     * Delete a document from Firestore using REST API
     */
    public function deleteDocument(string $collection, string $documentId): bool
    {
        try {
            $token = $this->getAccessToken();
            if (!$token) {
                return false;
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents/{$collection}/{$documentId}";

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $token,
            ])->delete($url);

            return $response->successful();

        } catch (\Throwable $e) {
            \Log::error('Error deleting document', ['error' => $e->getMessage()]);
            return false;
        }
    }

    /**
     * Convert PHP array to Firestore field format
     */
    protected function convertToFirestoreFormat(array $data): array
    {
        $result = [];
        
        foreach ($data as $key => $value) {
            $result[$key] = $this->convertValue($value);
        }
        
        return $result;
    }

    /**
     * Convert a single value to Firestore format
     */
    protected function convertValue($value): array
    {
        if (is_null($value)) {
            return ['nullValue' => null];
        } elseif (is_bool($value)) {
            return ['booleanValue' => $value];
        } elseif (is_int($value)) {
            return ['integerValue' => (string)$value];
        } elseif (is_float($value)) {
            return ['doubleValue' => $value];
        } elseif (is_string($value)) {
            return ['stringValue' => $value];
        } elseif (is_array($value)) {
            // Check if it's a sequential array (list) or associative array (map)
            if (array_values($value) === $value) {
                // Sequential array - convert to arrayValue
                return [
                    'arrayValue' => [
                        'values' => array_map(function($item) {
                            return $this->convertValue($item);
                        }, $value)
                    ]
                ];
            } else {
                // Associative array - convert to mapValue
                return ['mapValue' => ['fields' => $this->convertToFirestoreFormat($value)]];
            }
        } elseif ($value instanceof \DateTime) {
            return ['timestampValue' => $value->format('Y-m-d\TH:i:s\Z')];
        }
        
        return ['stringValue' => (string)$value];
    }

    /**
     * Convert Firestore fields back to PHP array
     */
    protected function convertFromFirestoreFormat(array $fields): array
    {
        $result = [];
        
        foreach ($fields as $key => $field) {
            if (isset($field['stringValue'])) {
                $result[$key] = $field['stringValue'];
            } elseif (isset($field['integerValue'])) {
                $result[$key] = (int)$field['integerValue'];
            } elseif (isset($field['doubleValue'])) {
                $result[$key] = $field['doubleValue'];
            } elseif (isset($field['booleanValue'])) {
                $result[$key] = $field['booleanValue'];
            } elseif (isset($field['arrayValue'])) {
                // Handle array values
                $result[$key] = [];
                if (isset($field['arrayValue']['values'])) {
                    foreach ($field['arrayValue']['values'] as $item) {
                        if (isset($item['stringValue'])) {
                            $result[$key][] = $item['stringValue'];
                        } elseif (isset($item['integerValue'])) {
                            $result[$key][] = (int)$item['integerValue'];
                        } elseif (isset($item['booleanValue'])) {
                            $result[$key][] = $item['booleanValue'];
                        } elseif (isset($item['mapValue'])) {
                            $result[$key][] = $this->convertFromFirestoreFormat($item['mapValue']['fields'] ?? []);
                        }
                    }
                }
            } elseif (isset($field['mapValue'])) {
                $result[$key] = $this->convertFromFirestoreFormat($field['mapValue']['fields'] ?? []);
            } elseif (isset($field['nullValue'])) {
                $result[$key] = null;
            }
        }
        
        return $result;
    }

    /**
     * Generate unique user ID
     */
    public function generateUserId(): int
    {
        // Get current timestamp in microseconds
        return (int) (microtime(true) * 10000);
    }

    /**
     * Create user document in Firestore
     */
    public function createUser($userId, $data)
    {
        if (!$this->enabled) {
            \Log::error('Firestore is not enabled - cannot create user');
            throw new \Exception('Firestore service is not available');
        }

        try {
            \Log::info('Creating user in Firestore', ['user_id' => $userId]);
            
            $preparedData = $this->prepareDataForFirestore($data);
            
            $result = $this->setDocument('users', (string)$userId, $preparedData);
            
            if (!$result) {
                throw new \Exception('Failed to write to Firestore');
            }
            
            return true;
            
        } catch (\Throwable $e) {
            \Log::error('Firestore user creation error', [
                'user_id' => $userId,
                'error' => $e->getMessage(),
            ]);
            throw $e;
        }
    }

    /**
     * Update user document in Firestore
     */
    public function updateUser($userId, $data)
    {
        if (!$this->enabled) {
            \Log::error('Firestore is not enabled - cannot update user');
            throw new \Exception('Firestore service is not available');
        }

        try {
            // Get existing user data
            $existingUser = $this->getUser($userId);
            
            if (!$existingUser) {
                throw new \Exception('User not found in Firestore');
            }

            // Merge with new data
            $updatedData = array_merge($existingUser, $data);
            
            // Update in Firestore
            return $this->setDocument('users', (string)$userId, $updatedData);
            
        } catch (\Throwable $e) {
            \Log::error('Firestore user update error', [
                'user_id' => $userId,
                'error' => $e->getMessage(),
            ]);
            throw $e;
        }
    }

    /**
     * Get user document from Firestore
     */
    public function getUser($userId)
    {
        if (!$this->enabled) {
            \Log::error('Firestore is not enabled - cannot get user');
            return null;
        }

        return $this->getDocument('users', (string)$userId);
    }

    /**
     * Get user by email from Firestore
     */
    public function getUserByEmail($email): ?array
    {
        if (!$this->enabled) {
            \Log::error('Firestore is not enabled - cannot query user by email');
            return null;
        }

        try {
            \Log::info('Querying user by email', ['email' => $email]);
            
            $results = $this->queryDocuments('users', 'user_email', 'EQUAL', $email);
            
            if (empty($results)) {
                \Log::info('No user found with email', ['email' => $email]);
                return null;
            }

            \Log::info('User found by email', ['email' => $email]);
            return $results[0];
            
        } catch (\Throwable $e) {
            \Log::error('Error getting user by email', [
                'email' => $email,
                'error' => $e->getMessage()
            ]);
            return null;
        }
    }

    /**
     * Delete user document from Firestore
     */
    public function deleteUser($userId)
    {
        if (!$this->enabled) {
            \Log::error('Firestore is not enabled - cannot delete user');
            return false;
        }

        return $this->deleteDocument('users', (string)$userId);
    }

    /**
     * Prepare data for Firestore by converting objects to appropriate formats
     */
    private function prepareDataForFirestore(array $data): array
    {
        $prepared = [];
        
        foreach ($data as $key => $value) {
            if (is_null($value)) {
                $prepared[$key] = null;
            } elseif ($value instanceof \DateTime) {
                $prepared[$key] = $value->format('Y-m-d H:i:s');
            } elseif (is_object($value) && method_exists($value, 'toDateTimeString')) {
                $prepared[$key] = $value->toDateTimeString();
            } elseif (is_array($value)) {
                $prepared[$key] = $this->prepareDataForFirestore($value);
            } elseif (is_bool($value)) {
                $prepared[$key] = $value;
            } elseif (is_int($value) || is_float($value)) {
                $prepared[$key] = $value;
            } else {
                $prepared[$key] = (string)$value;
            }
        }
        
        return $prepared;
    }

    /**
     * Get location by ID
     */
    public function getLocation($locationId)
    {
        if (!$this->enabled) {
            return null;
        }

        return $this->getDocument('locations', (string)$locationId);
    }

    /**
     * Get category by ID
     */
    public function getCategory($categoryId)
    {
        if (!$this->enabled) {
            return null;
        }

        return $this->getDocument('categories', (string)$categoryId);
    }

    /**
     * Get all categories from Firestore
     */
    public function getAllCategories(): array
    {
        if (!$this->enabled) {
            return [];
        }

        try {
            $token = $this->getAccessToken();
            if (!$token) {
                return [];
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents/categories";

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $token,
            ])->get($url);

            if ($response->successful()) {
                $data = $response->json();
                $categories = [];

                if (isset($data['documents'])) {
                    foreach ($data['documents'] as $doc) {
                        if (isset($doc['fields'])) {
                            $converted = $this->convertFromFirestoreFormat($doc['fields']);
                            // Extract document ID from the name field
                            if (isset($doc['name'])) {
                                $nameParts = explode('/', $doc['name']);
                                $docId = end($nameParts);
                                $converted['id'] = $docId;
                            }
                            $categories[] = $converted;
                        }
                    }
                }

                return $categories;
            }

            return [];

        } catch (\Throwable $e) {
            \Log::error('Error getting all categories', ['error' => $e->getMessage()]);
            return [];
        }
    }

    /**
     * Get all locations from Firestore
     */
    public function getAllLocations(): array
    {
        if (!$this->enabled) {
            return [];
        }

        try {
            $token = $this->getAccessToken();
            if (!$token) {
                return [];
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->projectId}/databases/(default)/documents/locations";

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $token,
            ])->get($url);

            if ($response->successful()) {
                $data = $response->json();
                $locations = [];

                if (isset($data['documents'])) {
                    foreach ($data['documents'] as $doc) {
                        if (isset($doc['fields'])) {
                            $converted = $this->convertFromFirestoreFormat($doc['fields']);
                            // Extract document ID from the name field
                            if (isset($doc['name'])) {
                                $nameParts = explode('/', $doc['name']);
                                $docId = end($nameParts);
                                $converted['id'] = $docId;
                            }
                            $locations[] = $converted;
                        }
                    }
                }

                return $locations;
            }

            return [];

        } catch (\Throwable $e) {
            \Log::error('Error getting all locations', ['error' => $e->getMessage()]);
            return [];
        }
    }

    /**
     * Create token document in Firestore
     */
    public function createToken($tokenId, $data)
    {
        if (!$this->enabled) {
            \Log::warning('Firestore not enabled - skipping token creation');
            return false;
        }

        try {
            \Log::info('Creating token in Firestore', ['token_id' => $tokenId]);
            
            $preparedData = $this->prepareDataForFirestore($data);
            
            return $this->setDocument('tokens', (string)$tokenId, $preparedData);
            
        } catch (\Throwable $e) {
            \Log::error('Firestore token creation error', [
                'token_id' => $tokenId,
                'error' => $e->getMessage(),
            ]);
            return false;
        }
    }

    /**
     * Update token document in Firestore
     */
    public function updateToken($tokenId, $data)
    {
        if (!$this->enabled) {
            return false;
        }

        try {
            // Get existing token
            $existingToken = $this->getToken($tokenId);
            
            if (!$existingToken) {
                return false;
            }

            // Merge with new data
            $updatedData = array_merge($existingToken, $data);
            
            return $this->setDocument('tokens', (string)$tokenId, $updatedData);
            
        } catch (\Throwable $e) {
            \Log::error('Firestore token update error', [
                'token_id' => $tokenId,
                'error' => $e->getMessage(),
            ]);
            return false;
        }
    }

    /**
     * Get token document from Firestore
     */
    public function getToken($tokenId)
    {
        if (!$this->enabled) {
            return null;
        }

        return $this->getDocument('tokens', (string)$tokenId);
    }

    /**
     * Delete token document from Firestore
     */
    public function deleteToken($tokenId)
    {
        if (!$this->enabled) {
            return true;
        }

        return $this->deleteDocument('tokens', (string)$tokenId);
    }

    /**
     * Delete all tokens for a user
     */
    public function deleteUserTokens($userId)
    {
        if (!$this->enabled) {
            return true;
        }

        try {
            $tokens = $this->queryDocuments('tokens', 'tokenable_id', 'EQUAL', $userId);
            
            foreach ($tokens as $token) {
                if (isset($token['token_id'])) {
                    $this->deleteToken($token['token_id']);
                }
            }
            
            return true;
        } catch (\Throwable $e) {
            \Log::error('Error deleting user tokens', ['error' => $e->getMessage()]);
            return false;
        }
    }

    /**
     * Health check for Firestore connection
     */
    public function healthCheck(): array
    {
        if (!$this->enabled) {
            return [
                'success' => false,
                'message' => 'Firestore not enabled'
            ];
        }

        try {
            $token = $this->getAccessToken();
            
            if (!$token) {
                return [
                    'success' => false,
                    'message' => 'Failed to get access token'
                ];
            }

            return [
                'success' => true,
                'message' => 'Firestore client initialized (HTTP REST mode)',
                'transport' => 'http',
                'project_id' => $this->projectId
            ];
        } catch (\Throwable $e) {
            return [
                'success' => false,
                'error' => $e->getMessage()
            ];
        }
    }
}