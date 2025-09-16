<?php

namespace App\Services;

use Illuminate\Support\Facades\Storage;

/**
 * Demo Data Service - File-based storage for demo purposes
 */
class DemoDataService
{
    private const ROLES_FILE = 'demo/roles.json';
    private const USERS_FILE = 'demo/users.json';

    /**
     * Initialize demo data
     */
    public function initialize(): void
    {
        $this->createRolesData();
        $this->createUsersData();
    }

    /**
     * Create roles data
     */
    private function createRolesData(): void
    {
        $roles = [
            [
                'id' => 1,
                'name' => 'exec',
                'display_name' => 'Field Executive',
                'description' => 'Field executive responsible for on-site operations',
                'is_active' => true
            ],
            [
                'id' => 2,
                'name' => 'delivery',
                'display_name' => 'Delivery Man',
                'description' => 'Delivery personnel for product transportation',
                'is_active' => true
            ],
            [
                'id' => 3,
                'name' => 'sales',
                'display_name' => 'Sales Person',
                'description' => 'Sales representative for customer relations',
                'is_active' => true
            ]
        ];

        Storage::put(self::ROLES_FILE, json_encode($roles, JSON_PRETTY_PRINT));
    }

    /**
     * Create demo users data
     */
    private function createUsersData(): void
    {
        $users = [
            [
                'id' => 1,
                'name' => 'John Doe',
                'email' => 'john@demo.com',
                'phone' => '9876543210',
                'role_id' => 1,
                'address' => '123 Main Street, Mumbai, Maharashtra',
                'aadhaar' => '123456789012',
                'pan' => 'ABCDE1234F',
                'is_verified' => true,
                'is_active' => true,
                'created_at' => now()->toISOString()
            ],
            [
                'id' => 2,
                'name' => 'Jane Smith',
                'email' => 'jane@demo.com',
                'phone' => '9876500000',
                'role_id' => 2,
                'address' => '456 Park Avenue, Delhi, Delhi',
                'aadhaar' => '234567890123',
                'pan' => 'PQRST6789K',
                'is_verified' => true,
                'is_active' => true,
                'created_at' => now()->toISOString()
            ],
            [
                'id' => 3,
                'name' => 'Ramesh Iyer',
                'email' => 'ramesh@demo.com',
                'phone' => '9876511111',
                'role_id' => 3,
                'address' => '789 Business District, Bangalore, Karnataka',
                'aadhaar' => '345678901234',
                'pan' => 'LMNOP5432H',
                'is_verified' => true,
                'is_active' => true,
                'created_at' => now()->toISOString()
            ]
        ];

        Storage::put(self::USERS_FILE, json_encode($users, JSON_PRETTY_PRINT));
    }

    /**
     * Get all roles
     */
    public function getRoles(): array
    {
        if (!Storage::exists(self::ROLES_FILE)) {
            $this->createRolesData();
        }

        $content = Storage::get(self::ROLES_FILE);
        return json_decode($content, true) ?? [];
    }

    /**
     * Get role by name
     */
    public function getRoleByName(string $name): ?array
    {
        $roles = $this->getRoles();
        
        foreach ($roles as $role) {
            if ($role['name'] === $name) {
                return $role;
            }
        }

        return null;
    }

    /**
     * Get all users
     */
    public function getUsers(): array
    {
        if (!Storage::exists(self::USERS_FILE)) {
            $this->createUsersData();
        }

        $content = Storage::get(self::USERS_FILE);
        return json_decode($content, true) ?? [];
    }

    /**
     * Find user by phone and role
     */
    public function findUserByPhoneAndRole(string $phone, string $roleName): ?array
    {
        $users = $this->getUsers();
        $role = $this->getRoleByName($roleName);

        if (!$role) {
            return null;
        }

        foreach ($users as $user) {
            if ($user['phone'] === $phone && $user['role_id'] === $role['id']) {
                return array_merge($user, ['role_name' => $role['name']]);
            }
        }

        return null;
    }

    /**
     * Create new user
     */
    public function createUser(array $userData): array
    {
        $users = $this->getUsers();
        
        // Generate new ID
        $maxId = 0;
        foreach ($users as $user) {
            if ($user['id'] > $maxId) {
                $maxId = $user['id'];
            }
        }

        $newUser = array_merge($userData, [
            'id' => $maxId + 1,
            'is_verified' => false,
            'is_active' => true,
            'created_at' => now()->toISOString(),
            'updated_at' => now()->toISOString()
        ]);

        $users[] = $newUser;
        Storage::put(self::USERS_FILE, json_encode($users, JSON_PRETTY_PRINT));

        return $newUser;
    }

    /**
     * Check if user exists by phone and role
     */
    public function userExists(string $phone, string $roleName): bool
    {
        return $this->findUserByPhoneAndRole($phone, $roleName) !== null;
    }
}
