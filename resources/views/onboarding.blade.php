@extends('layouts.app', ['title' => 'Selamat Datang — GameSchedule'])

@section('content')
<div class="flex flex-col justify-center min-h-[80vh] py-12">
    <!-- Brand Header -->
    <div class="text-center mb-8">
        <div class="inline-flex items-center justify-center w-20 h-20 rounded-2xl bg-gradient-to-tr from-purple-600 to-blue-600 glow-purple mb-4">
            <i class="fa-solid fa-gamepad text-white text-4xl"></i>
        </div>
        <h1 class="text-3xl font-extrabold tracking-tight bg-clip-text text-transparent bg-gradient-to-r from-purple-400 to-cyan-400">
            GameSchedule
        </h1>
        <p class="text-slate-400 text-sm mt-1">Urus jadual permainan bersama kumpulan anda</p>
    </div>

    <!-- Onboarding Card -->
    <div class="glass-card rounded-2xl p-6 shadow-xl">
        <h2 class="text-lg font-bold text-slate-100 mb-6 text-center">Maklumat Pengguna</h2>

        <form action="{{ route('onboarding.complete') }}" method="POST">
            @csrf

            <!-- Display Name -->
            <div class="mb-5">
                <label for="display_name" class="block text-sm font-semibold text-slate-300 mb-2">Nama Paparan Anda</label>
                <div class="relative">
                    <span class="absolute inset-y-0 left-0 flex items-center pl-3 text-purple-400">
                        <i class="fa-solid fa-user"></i>
                    </span>
                    <input type="text" name="display_name" id="display_name" required
                        placeholder="Contoh: Ali, Ahmad, Zara..."
                        value="{{ old('display_name') }}"
                        class="w-full bg-[#131326] border border-white/10 rounded-xl py-3 pl-10 pr-4 text-slate-100 placeholder-slate-500 focus:outline-none focus:border-purple-500 focus:ring-1 focus:ring-purple-500 transition text-sm">
                </div>
                @error('display_name')
                    <span class="text-xs text-red-500 mt-1 block font-medium">{{ $message }}</span>
                @enderror
            </div>

            <!-- Role Selector -->
            <div class="mb-8" x-data="{ selectedRole: '{{ old('role', 'member') }}' }">
                <label class="block text-sm font-semibold text-slate-300 mb-2">Pilih Peranan Anda</label>
                
                <input type="hidden" name="role" :value="selectedRole">
                
                <div class="space-y-3">
                    <!-- Owner Card -->
                    <div @click="selectedRole = 'owner'" 
                        :class="selectedRole === 'owner' ? 'border-purple-500 bg-purple-900/10' : 'border-white/5 bg-[#131326]'"
                        class="border rounded-xl p-4 cursor-pointer flex items-start gap-3 transition">
                        <div :class="selectedRole === 'owner' ? 'bg-purple-600/20 text-purple-400' : 'bg-slate-800 text-slate-400'"
                            class="w-10 h-10 rounded-lg flex items-center justify-center shrink-0 transition">
                            <i class="fa-solid fa-shield-halved text-lg"></i>
                        </div>
                        <div class="flex-1">
                            <div class="flex justify-between items-center">
                                <span :class="selectedRole === 'owner' ? 'text-purple-400 font-bold' : 'text-slate-100'"
                                    class="text-sm font-semibold transition">Owner</span>
                                <i x-show="selectedRole === 'owner'" class="fa-solid fa-circle-check text-purple-500"></i>
                            </div>
                            <p class="text-xs text-slate-400 mt-1">Boleh cipta & padam jadual, serta meluluskan cadangan perubahan.</p>
                        </div>
                    </div>

                    <!-- Member Card -->
                    <div @click="selectedRole = 'member'" 
                        :class="selectedRole === 'member' ? 'border-purple-500 bg-purple-900/10' : 'border-white/5 bg-[#131326]'"
                        class="border rounded-xl p-4 cursor-pointer flex items-start gap-3 transition">
                        <div :class="selectedRole === 'member' ? 'bg-purple-600/20 text-purple-400' : 'bg-slate-800 text-slate-400'"
                            class="w-10 h-10 rounded-lg flex items-center justify-center shrink-0 transition">
                            <i class="fa-solid fa-users text-lg"></i>
                        </div>
                        <div class="flex-1">
                            <div class="flex justify-between items-center">
                                <span :class="selectedRole === 'member' ? 'text-purple-400 font-bold' : 'text-slate-100'"
                                    class="text-sm font-semibold transition">Member</span>
                                <i x-show="selectedRole === 'member'" class="fa-solid fa-circle-check text-purple-500"></i>
                            </div>
                            <p class="text-xs text-slate-400 mt-1">Boleh lihat jadual dan mencadangkan pertukaran masa jadual.</p>
                        </div>
                    </div>
                </div>
                @error('role')
                    <span class="text-xs text-red-500 mt-1 block font-medium">{{ $message }}</span>
                @enderror
            </div>

            <!-- Submit Button -->
            <button type="submit" class="w-full py-3.5 bg-gradient-to-r from-purple-600 to-blue-600 hover:from-purple-500 hover:to-blue-500 text-white rounded-xl font-bold tracking-wide transition shadow-lg shadow-purple-600/20 text-sm">
                <i class="fa-solid fa-rocket mr-2 animate-bounce"></i> Mula Sekarang
            </button>
        </form>
    </div>
</div>
@endsection
