<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    /**
     * Show onboarding form or redirect to dashboard if already onboarded.
     */
    public function showOnboarding(Request $request)
    {
        if ($request->session()->has('display_name')) {
            return redirect()->route('dashboard');
        }

        return view('onboarding');
    }

    /**
     * Complete onboarding by saving name and role into session.
     */
    public function completeOnboarding(Request $request)
    {
        $request->validate([
            'display_name' => 'required|string|min:2|max:50',
            'role' => 'required|in:owner,member',
        ], [
            'display_name.required' => 'Nama diperlukan.',
            'display_name.min' => 'Nama terlalu pendek (min 2 aksara).',
            'role.required' => 'Sila pilih peranan anda.',
        ]);

        $request->session()->put('display_name', trim($request->input('display_name')));
        $request->session()->put('role', $request->input('role'));
        
        // Give a temporary user ID for tracking edits
        if (!$request->session()->has('user_id')) {
            $request->session()->put('user_id', (string) Str::uuid());
        }

        return redirect()->route('dashboard')->with('success', 'Selamat Datang!');
    }

    /**
     * Reset onboarding session (logout/change role).
     */
    public function reset(Request $request)
    {
        $request->session()->forget(['display_name', 'role', 'user_id']);
        return redirect()->route('onboarding');
    }
}
