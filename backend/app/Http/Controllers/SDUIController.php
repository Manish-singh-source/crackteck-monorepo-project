<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Log;

/**
 * SDUI Controller - Serves Server-Driven UI JSON
 */
class SDUIController extends Controller
{
    /**
     * Get SDUI page data
     *
     * @param Request $request
     * @param string $page
     * @return JsonResponse
     */
    public function getPage(Request $request, string $page): JsonResponse
    {
        try {
            // Validate page name
            if (!$this->isValidPageName($page)) {
                return response()->json([
                    'error' => 'Invalid page name',
                    'message' => 'The requested page does not exist'
                ], 404);
            }

            // Get page data
            $pageData = $this->loadPageData($page);
            
            if (!$pageData) {
                return response()->json([
                    'error' => 'Page not found',
                    'message' => "SDUI page '{$page}' could not be loaded"
                ], 404);
            }

            // Validate JSON structure
            if (!$this->validatePageStructure($pageData)) {
                return response()->json([
                    'error' => 'Invalid page structure',
                    'message' => 'The page data does not conform to SDUI schema'
                ], 500);
            }

            return response()->json($pageData);

        } catch (\Exception $e) {
            Log::error('SDUI Controller Error', [
                'page' => $page,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'error' => 'Internal server error',
                'message' => 'Failed to load page data'
            ], 500);
        }
    }

    /**
     * Load page data from storage
     *
     * @param string $page
     * @return array|null
     */
    private function loadPageData(string $page): ?array
    {
        $filePath = "sdui/{$page}.json";
        
        // Check if file exists in storage
        if (!Storage::exists($filePath)) {
            // Create default page data if file doesn't exist
            $this->createDefaultPageData($page);
        }

        try {
            $jsonContent = Storage::get($filePath);
            return json_decode($jsonContent, true);
        } catch (\Exception $e) {
            Log::error('Failed to load SDUI page', [
                'page' => $page,
                'error' => $e->getMessage()
            ]);
            return null;
        }
    }

    /**
     * Create default page data
     *
     * @param string $page
     * @return void
     */
    private function createDefaultPageData(string $page): void
    {
        $defaultData = $this->getDefaultPageData($page);
        $filePath = storage_path("app/sdui/{$page}.json");

        try {
            // Ensure directory exists
            $directory = dirname($filePath);
            if (!is_dir($directory)) {
                mkdir($directory, 0755, true);
            }

            file_put_contents($filePath, json_encode($defaultData, JSON_PRETTY_PRINT));
        } catch (\Exception $e) {
            Log::error('Failed to create default SDUI page', [
                'page' => $page,
                'error' => $e->getMessage()
            ]);
        }
    }

    /**
     * Get default page data based on page name
     *
     * @param string $page
     * @return array
     */
    private function getDefaultPageData(string $page): array
    {
        switch ($page) {
            case 'role-selection':
                return [
                    'type' => 'Column',
                    'padding' => ['top' => 24, 'bottom' => 24, 'left' => 24, 'right' => 24],
                    'children' => [
                        [
                            'type' => 'Text',
                            'value' => 'Select your service role',
                            'style' => ['fontSize' => 24, 'fontWeight' => 'bold', 'color' => '#212121']
                        ],
                        [
                            'type' => 'Text',
                            'value' => 'You need to identify your role to continue.',
                            'style' => ['fontSize' => 14, 'color' => '#757575'],
                            'padding' => ['top' => 8, 'bottom' => 32]
                        ],
                        [
                            'type' => 'Button',
                            'label' => 'Field Executive',
                            'icon' => 'engineering',
                            'style' => ['backgroundColor' => '#007C2F', 'color' => '#FFFFFF'],
                            'padding' => ['bottom' => 16],
                            'action' => ['type' => 'navigate', 'route' => '/login-exec']
                        ],
                        [
                            'type' => 'Button',
                            'label' => 'Delivery Man',
                            'icon' => 'delivery_dining',
                            'style' => ['backgroundColor' => '#007C2F', 'color' => '#FFFFFF'],
                            'padding' => ['bottom' => 16],
                            'action' => ['type' => 'navigate', 'route' => '/login-delivery']
                        ],
                        [
                            'type' => 'Button',
                            'label' => 'Sales Person',
                            'icon' => 'person',
                            'style' => ['backgroundColor' => '#007C2F', 'color' => '#FFFFFF'],
                            'padding' => ['bottom' => 16],
                            'action' => ['type' => 'navigate', 'route' => '/login-sales']
                        ]
                    ]
                ];

            case 'login-exec':
                return $this->getLoginPageData('Field Executive');

            case 'login-delivery':
                return $this->getLoginPageData('Delivery Man');

            case 'login-sales':
                return $this->getLoginPageData('Sales Person');

            default:
                return [
                    'type' => 'Column',
                    'padding' => ['top' => 24, 'bottom' => 24, 'left' => 24, 'right' => 24],
                    'children' => [
                        [
                            'type' => 'Text',
                            'value' => 'Page Not Found',
                            'style' => ['fontSize' => 24, 'fontWeight' => 'bold', 'color' => '#212121']
                        ],
                        [
                            'type' => 'Text',
                            'value' => 'The requested page could not be found.',
                            'style' => ['fontSize' => 14, 'color' => '#757575']
                        ]
                    ]
                ];
        }
    }

    /**
     * Get login page data template
     *
     * @param string $roleTitle
     * @return array
     */
    private function getLoginPageData(string $roleTitle): array
    {
        return [
            'type' => 'Column',
            'padding' => ['top' => 24, 'bottom' => 24, 'left' => 24, 'right' => 24],
            'children' => [
                [
                    'type' => 'Text',
                    'value' => "Welcome Back, {$roleTitle}!",
                    'style' => ['fontSize' => 24, 'fontWeight' => 'bold', 'color' => '#212121']
                ],
                [
                    'type' => 'Text',
                    'value' => 'Please login to continue',
                    'style' => ['fontSize' => 14, 'color' => '#757575'],
                    'padding' => ['top' => 8, 'bottom' => 32]
                ],
                [
                    'type' => 'Input',
                    'label' => 'Phone number',
                    'keyboardType' => 'phone',
                    'validator' => 'required',
                    'padding' => ['bottom' => 24]
                ],
                [
                    'type' => 'Button',
                    'label' => 'Login',
                    'style' => ['backgroundColor' => '#007C2F', 'color' => '#FFFFFF'],
                    'padding' => ['bottom' => 16],
                    'action' => ['type' => 'navigate', 'route' => '/otp']
                ],
                [
                    'type' => 'Row',
                    'alignment' => 'center',
                    'padding' => ['top' => 16],
                    'children' => [
                        [
                            'type' => 'Text',
                            'value' => "Don't have account? ",
                            'style' => ['color' => '#757575']
                        ],
                        [
                            'type' => 'Link',
                            'label' => 'Sign Up',
                            'style' => ['color' => '#007C2F', 'fontWeight' => 'bold'],
                            'action' => ['type' => 'navigate', 'route' => '/signup']
                        ]
                    ]
                ]
            ]
        ];
    }

    /**
     * Validate page name
     *
     * @param string $page
     * @return bool
     */
    private function isValidPageName(string $page): bool
    {
        $allowedPages = [
            'role-selection',
            'login-exec',
            'login-delivery',
            'login-sales',
            'otp',
            'signup',
            'location'
        ];

        return in_array($page, $allowedPages) && preg_match('/^[a-z0-9\-]+$/', $page);
    }

    /**
     * Validate page structure
     *
     * @param array $pageData
     * @return bool
     */
    private function validatePageStructure(array $pageData): bool
    {
        // Basic validation - check if it has required fields
        if (!isset($pageData['type'])) {
            return false;
        }

        // Validate supported widget types
        $supportedTypes = [
            'Column', 'Row', 'Container', 'Text', 'Button',
            'Input', 'Image', 'Card', 'List', 'Link',
            'OtpInput', 'FileUpload', 'Checkbox', 'Dialog',
            'Timer', 'ScrollView' // 'MapView' temporarily disabled
        ];

        return in_array($pageData['type'], $supportedTypes);
    }
}
