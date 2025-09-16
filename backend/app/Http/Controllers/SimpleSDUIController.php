<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Log;

/**
 * Simple SDUI Controller - Direct file reading without Storage facade
 */
class SimpleSDUIController extends Controller
{
    /**
     * Get SDUI page data
     */
    public function getPage(Request $request, string $page): JsonResponse
    {
        try {
            // Sanitize page name
            $page = preg_replace('/[^a-z0-9\-]/', '', $page);
            
            // Define the file path
            $filePath = storage_path("app/sdui/{$page}.json");
            
            Log::info('SDUI page request', [
                'page' => $page,
                'file_path' => $filePath,
                'file_exists' => file_exists($filePath)
            ]);
            
            // Check if file exists
            if (!file_exists($filePath)) {
                Log::warning('SDUI page not found', ['page' => $page, 'path' => $filePath]);
                return response()->json([
                    'error' => 'PAGE_NOT_FOUND',
                    'message' => "SDUI page '{$page}' not found"
                ], 404);
            }
            
            // Read file content
            $content = file_get_contents($filePath);
            
            if ($content === false) {
                Log::error('Failed to read SDUI file', ['page' => $page, 'path' => $filePath]);
                return response()->json([
                    'error' => 'FILE_READ_ERROR',
                    'message' => 'Failed to read SDUI page content'
                ], 500);
            }
            
            // Decode JSON
            $data = json_decode($content, true);
            
            if (json_last_error() !== JSON_ERROR_NONE) {
                Log::error('Invalid JSON in SDUI file', [
                    'page' => $page,
                    'json_error' => json_last_error_msg()
                ]);
                return response()->json([
                    'error' => 'INVALID_JSON',
                    'message' => 'Invalid JSON format in SDUI page'
                ], 500);
            }
            
            Log::info('SDUI page served successfully', [
                'page' => $page,
                'data_size' => strlen($content)
            ]);
            
            return response()->json($data);
            
        } catch (\Exception $e) {
            Log::error('SDUI controller error', [
                'page' => $page,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            
            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Failed to load SDUI page'
            ], 500);
        }
    }
    
    /**
     * List available SDUI pages
     */
    public function listPages(): JsonResponse
    {
        try {
            $sduiPath = storage_path('app/sdui');
            
            if (!is_dir($sduiPath)) {
                return response()->json([
                    'error' => 'DIRECTORY_NOT_FOUND',
                    'message' => 'SDUI directory not found'
                ], 404);
            }
            
            $files = glob($sduiPath . '/*.json');
            $pages = [];
            
            foreach ($files as $file) {
                $pageName = basename($file, '.json');
                $pages[] = [
                    'name' => $pageName,
                    'url' => "/api/v1/sdui/{$pageName}",
                    'size' => filesize($file)
                ];
            }
            
            return response()->json([
                'pages' => $pages,
                'total' => count($pages)
            ]);
            
        } catch (\Exception $e) {
            Log::error('SDUI list pages error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            
            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Failed to list SDUI pages'
            ], 500);
        }
    }
}
