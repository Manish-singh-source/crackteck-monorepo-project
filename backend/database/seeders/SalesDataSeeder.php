<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\SalesTask;
use App\Models\SalesTarget;

class SalesDataSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Get sales users (role = 'sales')
        $salesUsers = User::where('role', 'sales')->get();

        if ($salesUsers->isEmpty()) {
            $this->command->info('No sales users found. Creating sample sales user...');

            // Create a sample sales user if none exists
            $salesUser = User::create([
                'name' => 'Sales Demo User',
                'email' => 'sales@cracktech.com',
                'phone' => '+91 9876543210',
                'role' => 'sales',
                'password' => bcrypt('password'),
                'email_verified_at' => now(),
            ]);

            $salesUsers = collect([$salesUser]);
        }

        foreach ($salesUsers as $user) {
            $this->command->info("Creating sales data for user: {$user->name}");

            // Create sales tasks for each user
            SalesTask::factory()
                ->count(5)
                ->create([
                    'user_id' => $user->id,
                ]);

            // Create sales targets for each user
            // Daily target
            SalesTarget::factory()
                ->create([
                    'user_id' => $user->id,
                    'period' => 'daily',
                    'period_start' => now()->startOfDay(),
                    'period_end' => now()->endOfDay(),
                    'target_amount' => 10000,
                    'achieved_amount' => 9000,
                ]);

            // Weekly target
            SalesTarget::factory()
                ->weekly()
                ->create([
                    'user_id' => $user->id,
                    'achieved_amount' => 45000,
                ]);

            // Monthly target
            SalesTarget::factory()
                ->monthly()
                ->create([
                    'user_id' => $user->id,
                    'achieved_amount' => 180000,
                ]);
        }

        $this->command->info('Sales data seeded successfully!');
    }
}
