<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\SalesTask>
 */
class SalesTaskFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $kinds = ['Meeting', 'Follow-Up'];
        $statuses = ['Pending', 'Completed', 'Cancelled'];
        $names = ['Khushi Yadav', 'Rahul Sharma', 'Priya Singh', 'Amit Kumar', 'Sneha Patel'];
        $companies = ['ABC Corp', 'XYZ Ltd', 'Tech Solutions', 'Digital Inc', 'Innovation Hub'];

        return [
            'user_id' => 1, // Will be overridden in seeder
            'kind' => $this->faker->randomElement($kinds),
            'lead_id' => 'L-' . str_pad($this->faker->numberBetween(1, 999), 3, '0', STR_PAD_LEFT),
            'meeting_id' => 'M-' . str_pad($this->faker->numberBetween(1, 999), 3, '0', STR_PAD_LEFT),
            'name' => $this->faker->randomElement($names),
            'email' => $this->faker->email,
            'date' => $this->faker->dateTimeBetween('today', '+7 days')->format('Y-m-d'),
            'time' => $this->faker->time('H:i'),
            'status' => $this->faker->randomElement($statuses),
            'notes' => $this->faker->randomElement([
                'Interested in Mac products',
                'Follow up on proposal',
                'Discuss pricing options',
                'Product demonstration required',
                'Budget approval pending'
            ]),
            'location' => $this->faker->randomElement($companies) . ' HQ',
            'agenda' => $this->faker->randomElement([
                'Product presentation',
                'Pricing discussion',
                'Contract negotiation',
                'Technical requirements',
                'Implementation timeline'
            ]),
            'follow_up_task' => $this->faker->randomElement([
                'Send proposal',
                'Schedule demo',
                'Prepare quotation',
                'Technical consultation',
                'Contract review'
            ]),
            'attachments' => null,
        ];
    }
}
