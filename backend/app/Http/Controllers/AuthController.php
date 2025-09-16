<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use App\Models\User;
use App\Services\DemoDataService;
use Carbon\Carbon;

/**
 * Authentication Controller - Handles login, OTP, and signup
 * Phase 2: Enhanced implementation with database integration
 */
class AuthController extends Controller
{
    private DemoDataService $demoDataService;

    public function __construct(DemoDataService $demoDataService)
    {
        $this->demoDataService = $demoDataService;
        $this->demoDataService->initialize();
    }

    /**
     * Check if phone number exists for role and initiate login
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function login(Request $request): JsonResponse
    {
        try {
            // Validate request
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|regex:/^[0-9]{10}$/',
                'role' => 'required|string|in:exec,delivery,sales'
            ]);

            if ($validator->fails()) {
                // Enhanced error logging for role validation
                Log::warning('Login validation failed', [
                    'errors' => $validator->errors(),
                    'request_data' => $request->all(),
                    'ip' => $request->ip()
                ]);

                // Check specifically for missing role
                if (!$request->has('role') || empty($request->input('role'))) {
                    return response()->json([
                        'error' => 'ROLE_REQUIRED',
                        'message' => 'Role is required for login',
                        'details' => 'Please select your role and try again'
                    ], 422);
                }

                return response()->json([
                    'error' => 'VALIDATION_FAILED',
                    'message' => 'Invalid input data',
                    'errors' => $validator->errors()
                ], 422);
            }

            $phone = $request->input('phone');
            $role = $request->input('role');

            // Log login attempt
            Log::info('Login attempt', [
                'phone' => $phone,
                'role' => $role,
                'ip' => $request->ip(),
                'user_agent' => $request->userAgent()
            ]);

            // Check if user exists for this role using demo data service
            $user = $this->demoDataService->findUserByPhoneAndRole($phone, $role);

            if (!$user) {
                return response()->json([
                    'error' => 'NOT_REGISTERED',
                    'message' => 'Phone number is not registered for this role',
                    'requireSignup' => true,
                    'data' => [
                        'phone' => $phone,
                        'role' => $role
                    ]
                ], 404);
            }

            // Generate and send OTP
            $otpResult = $this->generateAndSendOtp($user);

            if (!$otpResult['success']) {
                return response()->json([
                    'error' => 'OTP_GENERATION_FAILED',
                    'message' => 'Failed to send OTP. Please try again.'
                ], 500);
            }

            return response()->json([
                'success' => true,
                'requireOtp' => true,
                'message' => 'OTP sent to your phone number',
                'data' => [
                    'phone' => $phone,
                    'role' => $role,
                    'otp_expires_in' => 300 // 5 minutes
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('Login error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'request' => $request->all()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Login failed. Please try again.'
            ], 500);
        }
    }

    /**
     * Send OTP to existing user
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function sendOtp(Request $request): JsonResponse
    {
        try {
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|regex:/^[0-9]{10}$/',
                'role' => 'required|string|in:exec,delivery,sales'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'error' => 'VALIDATION_FAILED',
                    'message' => 'Invalid input data',
                    'errors' => $validator->errors()
                ], 422);
            }

            $phone = $request->input('phone');
            $role = $request->input('role');

            $user = User::where('phone', $phone)
                       ->where('role', $role)
                       ->where('is_active', true)
                       ->first();

            if (!$user) {
                return response()->json([
                    'error' => 'USER_NOT_FOUND',
                    'message' => 'User not found'
                ], 404);
            }

            $otpResult = $this->generateAndSendOtp($user);

            if (!$otpResult['success']) {
                return response()->json([
                    'error' => 'OTP_GENERATION_FAILED',
                    'message' => 'Failed to send OTP. Please try again.'
                ], 500);
            }

            return response()->json([
                'success' => true,
                'message' => 'OTP sent successfully',
                'data' => [
                    'phone' => $phone,
                    'otp_expires_in' => 300
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('Send OTP error', [
                'error' => $e->getMessage(),
                'request' => $request->all()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Failed to send OTP. Please try again.'
            ], 500);
        }
    }

    /**
     * Verify OTP
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        try {
            // Validate request
            $validator = Validator::make($request->all(), [
                'phone' => 'required|string|regex:/^[0-9]{10}$/',
                'otp' => 'required|string|regex:/^[0-9]{6}$/',
                'role' => 'required|string|in:exec,delivery,sales'
            ]);

            if ($validator->fails()) {
                // Enhanced error logging for role validation
                Log::warning('OTP verification validation failed', [
                    'errors' => $validator->errors(),
                    'request_data' => $request->all(),
                    'ip' => $request->ip()
                ]);

                // Check specifically for missing role
                if (!$request->has('role') || empty($request->input('role'))) {
                    return response()->json([
                        'error' => 'ROLE_REQUIRED',
                        'message' => 'Role is required for OTP verification',
                        'details' => 'Please select your role and try again'
                    ], 422);
                }

                return response()->json([
                    'error' => 'VALIDATION_FAILED',
                    'message' => 'Invalid input data',
                    'errors' => $validator->errors()
                ], 422);
            }

            $phone = $request->input('phone');
            $otp = $request->input('otp');
            $role = $request->input('role');

            // Log OTP verification attempt
            Log::info('OTP verification attempt', [
                'phone' => $phone,
                'role' => $role,
                'ip' => $request->ip()
            ]);

            // Find user using demo data service
            $user = $this->demoDataService->findUserByPhoneAndRole($phone, $role);

            if (!$user) {
                return response()->json([
                    'error' => 'USER_NOT_FOUND',
                    'message' => 'User not found'
                ], 404);
            }

            // Demo phase: OTP is always 123456
            if ($otp !== '123456') {
                return response()->json([
                    'error' => 'INVALID_OTP',
                    'message' => 'The OTP you entered is incorrect'
                ], 401);
            }

            $token = $this->generateDummyToken($phone, $role);

            return response()->json([
                'success' => true,
                'message' => 'Login successful',
                'token' => $token,
                'user' => [
                    'id' => $user->id,
                    'phone' => $user->phone,
                    'role' => $user->role,
                    'name' => $user->name,
                    'is_verified' => $user->is_verified
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('OTP verification error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'request' => $request->all()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'OTP verification failed. Please try again.'
            ], 500);
        }
    }

    /**
     * Sign up new user
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function signUp(Request $request): JsonResponse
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
                    'error' => 'VALIDATION_FAILED',
                    'message' => 'Invalid input data',
                    'errors' => $validator->errors()
                ], 422);
            }

            $phone = $request->input('phone');
            $name = $request->input('name');
            $role = $request->input('role');
            $email = $request->input('email');
            $address = $request->input('address');
            $aadhaar = $request->input('aadhaar');
            $pan = $request->input('pan');

            // Log signup attempt
            Log::info('Signup attempt', [
                'phone' => $phone,
                'name' => $name,
                'role' => $role,
                'ip' => $request->ip()
            ]);

            // Check if user already exists using demo data service
            if ($this->demoDataService->userExists($phone, $role)) {
                return response()->json([
                    'error' => 'USER_EXISTS',
                    'message' => 'Phone number is already registered for this role'
                ], 409);
            }

            // Get role information
            $roleData = $this->demoDataService->getRoleByName($role);
            if (!$roleData) {
                return response()->json([
                    'error' => 'INVALID_ROLE',
                    'message' => 'Invalid role specified'
                ], 400);
            }

            // Create user using demo data service
            $userData = [
                'name' => $name,
                'phone' => $phone,
                'role_id' => $roleData['id'],
                'email' => $email,
                'address' => $address,
                'aadhaar' => $aadhaar,
                'pan' => $pan
            ];

            $user = $this->demoDataService->createUser($userData);

            Log::info('User created successfully', [
                'user_id' => $user->id,
                'phone' => $phone,
                'role' => $role
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Account created successfully. You can now login.',
                'data' => [
                    'user_id' => $user->id,
                    'phone' => $phone,
                    'name' => $name,
                    'role' => $role
                ]
            ], 201);

        } catch (\Exception $e) {
            Log::error('Signup error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'request' => $request->all()
            ]);

            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Signup failed. Please try again.'
            ], 500);
        }
    }

    /**
     * Generate and send OTP to user
     *
     * @param User $user
     * @return array
     */
    private function generateAndSendOtp(User $user): array
    {
        try {
            // Generate 6-digit OTP
            $otp = str_pad(random_int(100000, 999999), 6, '0', STR_PAD_LEFT);
            $expiry = Carbon::now()->addMinutes(5);

            // Update user with OTP
            $user->update([
                'otp_code' => $otp,
                'otp_expiry' => $expiry
            ]);

            // Log OTP generation (don't log actual OTP in production)
            Log::info('OTP generated', [
                'user_id' => $user->id,
                'phone' => $user->phone,
                'expiry' => $expiry->toDateTimeString()
            ]);

            // In production, integrate with SMS service (Twilio, AWS SNS, etc.)
            // For now, we'll just log it for testing
            Log::info('OTP for testing', [
                'phone' => $user->phone,
                'otp' => $otp // Remove this in production!
            ]);

            return [
                'success' => true,
                'otp' => $otp // Remove this in production!
            ];

        } catch (\Exception $e) {
            Log::error('OTP generation failed', [
                'user_id' => $user->id,
                'error' => $e->getMessage()
            ]);

            return [
                'success' => false,
                'error' => $e->getMessage()
            ];
        }
    }

    /**
     * Handle document file uploads
     *
     * @param array $files
     * @return array
     */
    private function handleDocumentUploads(array $files): array
    {
        try {
            $documents = [];
            $allowedTypes = ['jpg', 'jpeg', 'png', 'pdf'];
            $maxSize = 2 * 1024 * 1024; // 2MB

            foreach ($files as $file) {
                // Validate file
                if (!$file->isValid()) {
                    return [
                        'success' => false,
                        'message' => 'Invalid file uploaded'
                    ];
                }

                $extension = strtolower($file->getClientOriginalExtension());
                if (!in_array($extension, $allowedTypes)) {
                    return [
                        'success' => false,
                        'message' => 'Only JPG, PNG, and PDF files are allowed'
                    ];
                }

                if ($file->getSize() > $maxSize) {
                    return [
                        'success' => false,
                        'message' => 'File size must be less than 2MB'
                    ];
                }

                // Store file
                $filename = time() . '_' . uniqid() . '.' . $extension;
                $path = $file->storeAs('documents', $filename, 'public');

                $documents[] = [
                    'original_name' => $file->getClientOriginalName(),
                    'filename' => $filename,
                    'path' => $path,
                    'size' => $file->getSize(),
                    'type' => $file->getMimeType(),
                    'uploaded_at' => Carbon::now()->toDateTimeString()
                ];
            }

            return [
                'success' => true,
                'documents' => $documents
            ];

        } catch (\Exception $e) {
            Log::error('Document upload failed', [
                'error' => $e->getMessage()
            ]);

            return [
                'success' => false,
                'message' => 'Failed to upload documents'
            ];
        }
    }

    /**
     * Generate dummy JWT token for Phase 2
     *
     * @param string $phone
     * @param string $role
     * @return string
     */
    private function generateDummyToken(string $phone, string $role): string
    {
        // Phase 2: Simple base64 encoded token
        // In production, use proper JWT with signing
        $payload = [
            'phone' => $phone,
            'role' => $role,
            'issued_at' => time(),
            'expires_at' => time() + (24 * 60 * 60) // 24 hours
        ];

        return base64_encode(json_encode($payload));
    }

    /**
     * Get role display name
     *
     * @param string $role
     * @return string
     */
    private function getRoleDisplayName(string $role): string
    {
        switch ($role) {
            case 'exec':
                return 'Field Executive';
            case 'delivery':
                return 'Delivery Man';
            case 'sales':
                return 'Sales Person';
            default:
                return 'User';
        }
    }

    /**
     * Logout user
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function logout(Request $request): JsonResponse
    {
        // Phase 2: Simple response
        // In production, invalidate token from blacklist/cache

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully'
        ]);
    }

    /**
     * Get user profile
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function profile(Request $request): JsonResponse
    {
        try {
            // In production, extract user from JWT token
            // For now, return dummy profile
            return response()->json([
                'success' => true,
                'user' => [
                    'id' => 1,
                    'name' => 'Test User',
                    'phone' => '9876543210',
                    'role' => 'exec',
                    'email' => 'test@example.com',
                    'is_verified' => true
                ]
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'error' => 'INTERNAL_ERROR',
                'message' => 'Failed to fetch profile'
            ], 500);
        }
    }

    /**
     * Save user location coordinates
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

            Log::info("Saving location for phone: $phone, lat: $latitude, lng: $longitude");

            // Find user by phone
            $user = User::where('phone', $phone)->first();

            if (!$user) {
                return response()->json([
                    'status' => 'USER_NOT_FOUND',
                    'message' => 'User not found'
                ], 404);
            }

            // Update user location
            $user->latitude = $latitude;
            $user->longitude = $longitude;
            $user->save();

            Log::info("Location saved successfully for user: {$user->id}");

            return response()->json([
                'status' => 'LOCATION_SAVED',
                'role' => $user->role,
                'message' => 'Location saved successfully'
            ]);

        } catch (\Exception $e) {
            Log::error('Save location error: ' . $e->getMessage());
            return response()->json([
                'status' => 'ERROR',
                'message' => 'Failed to save location'
            ], 500);
        }
    }
}
