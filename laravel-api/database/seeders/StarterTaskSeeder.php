<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Task;
use App\Models\User;
use Illuminate\Database\Seeder;

class StarterTaskSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $workCategory = Category::firstOrCreate(['name' => 'Werk']);
        $personalCategory = Category::firstOrCreate(['name' => 'Persoonlijk']);

        foreach (User::all() as $user) {
            $hasTasks = Task::where('user_id', $user->id)->exists();

            if ($hasTasks) {
                continue;
            }

            Task::create([
                'title' => 'Welkom! Dit is je eerste taak',
                'description' => 'Starter taak voor demo',
                'status' => 'pending',
                'category_id' => $workCategory->id,
                'user_id' => $user->id,
            ]);

            Task::create([
                'title' => 'Voeg een nieuwe taak toe',
                'description' => 'Gebruik de plus-knop in de app',
                'status' => 'pending',
                'category_id' => $personalCategory->id,
                'user_id' => $user->id,
            ]);
        }
    }
}
