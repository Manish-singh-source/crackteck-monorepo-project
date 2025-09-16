<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\SalesTarget>
 */
class SalesTargetFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $targetAmount = $this->faker->numberBetween(5000, 20000);
        $achievedAmount = $this->faker->numberBetween(0, $targetAmount);

        return [
            'user_id' => 1, // Will be overridden in seeder
            'period' => 'daily',
            'period_start' => now()->startOfDay(),
            'period_end' => now()->endOfDay(),
            'target_amount' => $targetAmount,
            'achieved_amount' => $achievedAmount,
        ];
    }

    /**
     * Create a weekly target
     */
    public function weekly(): static
    {
        return $this->state(fn (array $attributes) => [
            'period' => 'weekly',
            'period_start' => now()->startOfWeek(),
            'period_end' => now()->endOfWeek(),
            'target_amount' => $this->faker->numberBetween(30000, 100000),
        ]);
    }

    /**
     * Create a monthly target
     */
    public function monthly(): static
    {
        return $this->state(fn (array $attributes) => [
            'period' => 'monthly',
            'period_start' => now()->startOfMonth(),
            'period_end' => now()->endOfMonth(),
            'target_amount' => $this->faker->numberBetween(100000, 500000),
        ]);
    }
}
