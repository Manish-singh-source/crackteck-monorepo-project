<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // Insert demo users for testing
        $roles = DB::table('roles')->get()->keyBy('name');

        DB::table('users')->insert([
            [
                'name' => 'John Doe',
                'email' => 'john@demo.com',
                'phone' => '9876543210',
                'role_id' => $roles['exec']->id,
                'address' => '123 Main Street, Mumbai, Maharashtra',
                'aadhaar' => '123456789012',
                'pan' => 'ABCDE1234F',
                'is_verified' => true,
                'is_active' => true,
                'password' => Hash::make('password123'),
                'created_at' => now(),
                'updated_at' => now()
            ],
            [
                'name' => 'Jane Smith',
                'email' => 'jane@demo.com',
                'phone' => '9876500000',
                'role_id' => $roles['delivery']->id,
                'address' => '456 Park Avenue, Delhi, Delhi',
                'aadhaar' => '234567890123',
                'pan' => 'PQRST6789K',
                'is_verified' => true,
                'is_active' => true,
                'password' => Hash::make('password123'),
                'created_at' => now(),
                'updated_at' => now()
            ],
            [
                'name' => 'Ramesh Iyer',
                'email' => 'ramesh@demo.com',
                'phone' => '9876511111',
                'role_id' => $roles['sales']->id,
                'address' => '789 Business District, Bangalore, Karnataka',
                'aadhaar' => '345678901234',
                'pan' => 'LMNOP5432H',
                'is_verified' => true,
                'is_active' => true,
                'password' => Hash::make('password123'),
                'created_at' => now(),
                'updated_at' => now()
            ]
        ]);
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        // Remove demo users
        DB::table('users')->whereIn('phone', [
            '9876543210',
            '9876500000',
            '9876511111'
        ])->delete();
    }
};
