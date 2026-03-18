<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\User;
use App\Models\Category;
use App\Models\Task;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        // Give new users starter data so the app immediately shows working task flows.
        $workCategory = Category::firstOrCreate(['name' => 'Werk']);
        $personalCategory = Category::firstOrCreate(['name' => 'Persoonlijk']);

        Task::create([
            'title' => 'Welkom! Dit is je eerste taak',
            'description' => 'Je registratie werkt. Je kunt nu taken toevoegen, bekijken en afronden.',
            'status' => 'pending',
            'category_id' => $workCategory->id,
            'user_id' => $user->id,
        ]);

        Task::create([
            'title' => 'Probeer een tweede taak toe te voegen',
            'description' => 'Gebruik de + knop in de app om je eigen taak aan te maken.',
            'status' => 'pending',
            'category_id' => $personalCategory->id,
            'user_id' => $user->id,
        ]);

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
        ], 201);
    }

    public function login(Request $request)
    {
        if (!auth()->attempt($request->only('email', 'password'))) {
            return response()->json([
                'message' => 'Invalid login details'
            ], 401);
        }

        $user = User::where('email', $request['email'])->firstOrFail();

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
        ]);
    }

    public function logout()
    {
        auth()->user()->tokens()->delete();

        return response()->json([
            'message' => 'Successfully logged out'
        ]);
    }
}
