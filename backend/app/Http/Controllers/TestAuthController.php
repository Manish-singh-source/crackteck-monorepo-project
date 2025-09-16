<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Log;

/**
 * Test Authentication Controller - Hardcoded demo data
 */
class TestAuthController extends Controller
{
    // Hardcoded demo users
    private array $demoUsers = [
        [
            'id' => 1,
            'name' => 'John Doe',
            'phone' => '9876543210',
            'role' => 'exec',
            'email' => 'john@demo.com',
            'address' => '123 Main Street, Mumbai, Maharashtra',
            'aadhaar' => '123456789012',
            'pan' => 'ABCDE1234F',
            'is_verified' => true,
            'is_active' => true
        ],
        [
            'id' => 2,
            'name' => 'Jane Smith',
            'phone' => '9876500000',
            'role' => 'delivery',
            'email' => 'jane@demo.com',
            'address' => '456 Park Avenue, Delhi, Delhi',
            'aadhaar' => '234567890123',
            'pan' => 'PQRST6789K',
            'is_verified' => true,
            'is_active' => true
        ],
        [
            'id' => 3,
            'name' => 'Ramesh Iyer',
            'phone' => '9876511111',
            'role' => 'sales',
            'email' => 'ramesh@demo.com',
            'address' => '789 Business District, Bangalore, Karnataka',
            'aadhaar' => '345678901234',
            'pan' => 'LMNOP5432H',
            'is_verified' => true,
            'is_active' => true
        ]
    ];

    /**
     * Login with phone number
     */
    public function login(Request $request): JsonResponse
    {
        try {
            // Validate request
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|size:10',
                'role' => 'required|string|in:exec,delivery,sales'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'error' => 'VALIDATION_ERROR',
                    'message' => 'Invalid input data',
                    'details' => $validator->errors()
                ], 400);
            }

            $phone = $request->input('phone');
            $role = $request->input('role');

            // Find user in demo data
            $user = collect($this->demoUsers)->first(function ($user) use ($phone, $role) {
                return $user['phone'] === $phone && $user['role'] === $role;
            });

            if ($user) {
                Log::info('Login attempt for existing user', [
                    'phone' => $phone,
                    'role' => $role,
                    'user_id' => $user['id']
                ]);

                return response()->json([
                    'status' => 'SUCCESS',
                    'requireOtp' => true,
                    'message' => 'OTP required for verification'
                ]);
            } else {
                Log::info('Login attempt for non-existing user', [
                    'phone' => $phone,
                    'role' => $role
                ]);

                return response()->json([
                    'error' => 'NOT_REGISTERED',
                    'message' => 'Phone number is not registered for this role'
                ], 404);
            }

        } catch (\Exception $e) {
            Log::error('Login error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Login failed due to server error'
            ], 500);
        }
    }

    /**
     * Send OTP (resend functionality)
     */
    public function sendOtp(Request $request): JsonResponse
    {
        try {
            // Validate request
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|size:10',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'error' => 'VALIDATION_ERROR',
                    'message' => 'Invalid input data',
                    'details' => $validator->errors()
                ], 400);
            }

            $phone = $request->input('phone');

            // Log the request
            Log::info('Send OTP request', ['phone' => $phone]);

            // In demo mode, we always return success
            // In production, this would generate and send a new OTP
            return response()->json([
                'status' => 'OTP_SENT',
                'message' => 'OTP sent successfully',
                'demo_note' => 'In demo mode, use OTP: 123456'
            ]);

        } catch (\Exception $e) {
            Log::error('Send OTP error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'error' => 'SERVER_ERROR',
                'message' => 'Failed to send OTP'
            ], 500);
        }
    }

    /**
     * Verify OTP
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        try {
            // Validate request
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|size:10',
                'otp' => 'required|string|size:6',
                'role' => 'required|string|in:exec,delivery,sales'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'error' => 'VALIDATION_ERROR',
                    'message' => 'Invalid input data',
                    'details' => $validator->errors()
                ], 400);
            }

            $phone = $request->input('phone');
            $otp = $request->input('otp');
            $role = $request->input('role');

            // Demo phase: OTP is always 123456
            if ($otp !== '123456') {
                Log::info('Invalid OTP attempt', [
                    'phone' => $phone,
                    'otp' => $otp,
                    'role' => $role
                ]);

                return response()->json([
                    'error' => 'INVALID_OTP',
                    'message' => 'Invalid OTP provided'
                ], 400);
            }

            // Find user in demo data
            $user = collect($this->demoUsers)->first(function ($user) use ($phone, $role) {
                return $user['phone'] === $phone && $user['role'] === $role;
            });

            if (!$user) {
                return response()->json([
                    'error' => 'USER_NOT_FOUND',
                    'message' => 'User not found'
                ], 404);
            }

            Log::info('Successful OTP verification', [
                'phone' => $phone,
                'role' => $role,
                'user_id' => $user['id']
            ]);

            return response()->json([
                'status' => 'VERIFIED',
                'message' => 'OTP verified successfully',
                'user' => [
                    'id' => $user['id'],
                    'name' => $user['name'],
                    'phone' => $user['phone'],
                    'role' => $user['role']
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('OTP verification error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'OTP verification failed due to server error'
            ], 500);
        }
    }

    /**
     * Sign up new user
     */
    public function signup(Request $request): JsonResponse
    {
        try {
            // Validate request
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|regex:/^[0-9]{10}$/',
                'name' => 'required|string|min:2|max:100',
                'role' => 'required|string|in:exec,delivery,sales',
                'email' => 'nullable|email|max:255',
                'address' => 'nullable|string|max:500',
                'aadhaar' => 'nullable|string|regex:/^[0-9]{12}$/',
                'pan' => 'nullable|string|regex:/^[A-Z]{5}[0-9]{4}[A-Z]{1}$/'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'error' => 'VALIDATION_ERROR',
                    'message' => 'Invalid input data',
                    'details' => $validator->errors()
                ], 400);
            }

            $name = $request->input('name');
            $phone = $request->input('phone');
            $role = $request->input('role');
            $email = $request->input('email');
            $address = $request->input('address');
            $aadhaar = $request->input('aadhaar');
            $pan = $request->input('pan');

            // Check if user already exists
            $existingUser = collect($this->demoUsers)->first(function ($user) use ($phone, $role) {
                return $user['phone'] === $phone && $user['role'] === $role;
            });

            if ($existingUser) {
                return response()->json([
                    'error' => 'USER_EXISTS',
                    'message' => 'Phone number is already registered for this role'
                ], 409);
            }

            // Simulate user creation
            $newUserId = count($this->demoUsers) + 1;

            Log::info('New user registered', [
                'user_id' => $newUserId,
                'phone' => $phone,
                'role' => $role,
                'name' => $name
            ]);

            return response()->json([
                'status' => 'REGISTERED',
                'message' => 'User registered successfully',
                'user' => [
                    'id' => $newUserId,
                    'name' => $name,
                    'phone' => $phone,
                    'role' => $role
                ]
            ], 201);

        } catch (\Exception $e) {
            Log::error('Signup error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Signup failed due to server error'
            ], 500);
        }
    }

    /**
     * Get demo users (for testing)
     */
    public function getDemoUsers(): JsonResponse
    {
        return response()->json([
            'users' => $this->demoUsers,
            'message' => 'Demo users retrieved successfully'
        ]);
    }

    /**
     * Save user location coordinates (Demo implementation)
     */
    public function saveLocation(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|min:10|max:15',
                'latitude' => 'required|numeric|between:-90,90',
                'longitude' => 'required|numeric|between:-180,180'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'status' => 'VALIDATION_ERROR',
                    'message' => 'Invalid input data',
                    'errors' => $validator->errors()
                ], 400);
            }

            $phone = $request->input('phone');
            $latitude = $request->input('latitude');
            $longitude = $request->input('longitude');

            Log::info("Demo: Saving location for phone: $phone, lat: $latitude, lng: $longitude");

            // Find user by phone in demo data
            $user = collect($this->demoUsers)->firstWhere('phone', $phone);

            if (!$user) {
                return response()->json([
                    'status' => 'USER_NOT_FOUND',
                    'message' => 'User not found'
                ], 404);
            }

            // In demo mode, we just log the location (no actual database save)
            Log::info("Demo: Location would be saved for user: {$user['name']} (Role: {$user['role']})");

            return response()->json([
                'status' => 'LOCATION_SAVED',
                'role' => $user['role'],
                'message' => 'Location saved successfully',
                'demo_note' => 'In demo mode, location is logged but not persisted'
            ]);

        } catch (\Exception $e) {
            Log::error('Demo save location error: ' . $e->getMessage());
            return response()->json([
                'status' => 'ERROR',
                'message' => 'Failed to save location'
            ], 500);
        }
    }
}
