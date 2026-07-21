@extends('layouts.app', ['title' => 'Dashboard — GameSchedule'])

@section('content')
<div x-data="{ 
    showAddModal: false, 
    showEditModal: false, 
    showProposeModal: false,
    selectedSchedule: {},
    editScheduleData: { id: '', game_name: '', day: 'Isnin', date: '', start_time: '', end_time: '', notes: '' },
    proposeScheduleData: { id: '', game_name: '', day: 'Isnin', date: '', start_time: '', end_time: '', reason: '' }
}">

    <!-- Alert / Toast Messages -->
    @if(session('success'))
        <div class="fixed top-4 left-4 right-4 max-w-sm mx-auto bg-green-500/10 border border-green-500/30 text-green-400 p-4 rounded-xl flex items-center gap-3 z-50 backdrop-blur-md"
            x-data="{ show: true }" x-show="show" x-init="setTimeout(() => show = false, 4000)">
            <i class="fa-solid fa-circle-check text-lg"></i>
            <span class="text-xs font-semibold">{{ session('success') }}</span>
        </div>
    @endif
    @if(session('error'))
        <div class="fixed top-4 left-4 right-4 max-w-sm mx-auto bg-red-500/10 border border-red-500/30 text-red-400 p-4 rounded-xl flex items-center gap-3 z-50 backdrop-blur-md"
            x-data="{ show: true }" x-show="show" x-init="setTimeout(() => show = false, 4000)">
            <i class="fa-solid fa-circle-xmark text-lg"></i>
            <span class="text-xs font-semibold">{{ session('error') }}</span>
        </div>
    @endif

    <!-- ──────────────────────────────────────────────────────────────
         TAB 1: DASHBOARD
         ────────────────────────────────────────────────────────────── -->
    <div id="tab-dashboard" class="space-y-6">
        <!-- Top App Bar -->
        <div class="flex justify-between items-center">
            <div>
                <h1 class="text-lg font-bold text-slate-100 flex items-center gap-2">
                    Helo, {{ session('display_name') }}! 👋
                </h1>
                <p class="text-xs text-slate-400">{{ \Carbon\Carbon::now()->locale('ms')->translatedFormat('d F Y') }}</p>
            </div>
            
            @if(session('role') === 'owner' && $pendingCount > 0)
                <button onclick="switchTab('requests')" class="flex items-center gap-2 px-3 py-1.5 bg-amber-500/10 border border-amber-500/20 text-amber-400 rounded-full font-semibold text-xs animate-pulse">
                    <i class="fa-solid fa-clock-rotate-left"></i>
                    <span>{{ $pendingCount }} Pending</span>
                </button>
            @endif
        </div>

        <!-- Today's Schedule Section -->
        <div>
            <h2 class="text-xs font-bold text-slate-400 uppercase tracking-widest mb-3">Jadual Hari Ini</h2>
            @if($todaySchedules->isEmpty())
                <div class="glass-card rounded-2xl p-6 text-center text-slate-500 text-sm">
                    <i class="fa-solid fa-calendar-xmark text-2xl mb-2 text-slate-600"></i>
                    <p>Tiada jadual game hari ini</p>
                </div>
            @else
                <div class="space-y-3">
                    @foreach($todaySchedules as $today)
                        <div class="glass-card rounded-2xl p-4 flex items-center gap-4 hover:border-purple-500/30 transition duration-200 cursor-pointer"
                            @click="selectedSchedule = {{ json_encode($today) }}; proposeScheduleData = {{ json_encode($today) }}; editScheduleData = {{ json_encode($today) }}; {{ session('role') === 'owner' ? 'showEditModal = true' : 'showProposeModal = true' }}">
                            <div class="w-12 h-12 rounded-xl bg-gradient-to-tr from-purple-600 to-blue-600 flex items-center justify-center text-white shrink-0">
                                <i class="fa-solid fa-sports-esports text-xl"></i>
                            </div>
                            <div class="flex-1 min-w-0">
                                <h3 class="font-bold text-sm text-slate-100 truncate">{{ $today->game_name }}</h3>
                                <p class="text-xs text-slate-400 mt-0.5">
                                    {{ \Carbon\Carbon::parse($today->start_time)->format('h:mm A') }} - {{ \Carbon\Carbon::parse($today->end_time)->format('h:mm A') }}
                                </p>
                            </div>
                            <span class="px-2 py-1 bg-green-500/15 text-green-400 rounded-lg text-[10px] font-bold tracking-wide uppercase shrink-0">
                                Hari Ini
                            </span>
                        </div>
                    @endforeach
                </div>
            @endif
        </div>

        <!-- Weekly Calendar Section -->
        <div>
            <h2 class="text-xs font-bold text-slate-400 uppercase tracking-widest mb-3">Jadual Mingguan</h2>
            <div class="glass-card rounded-2xl p-4">
                <div class="flex justify-between items-center gap-1">
                    @php
                        $now = \Carbon\Carbon::now();
                        $startOfWeek = $now->copy()->startOfWeek();
                        $days = ['Isn', 'Sel', 'Rab', 'Kha', 'Jum', 'Sab', 'Aha'];
                        $fullDays = ['Isnin', 'Selasa', 'Rabu', 'Khamis', 'Jumaat', 'Sabtu', 'Ahad'];
                    @endphp
                    @for($i = 0; $i < 7; $i++)
                        @php
                            $currentDay = $startOfWeek->copy()->addDays($i);
                            $isToday = $currentDay->isToday();
                            $dayNameFull = $fullDays[$i];
                            $hasGame = $allSchedules->contains('day', $dayNameFull);
                        @endphp
                        <div class="flex flex-col items-center flex-1">
                            <span class="text-[10px] font-bold {{ $isToday ? 'text-purple-400' : 'text-slate-500' }}">{{ $days[$i] }}</span>
                            <div class="w-8 h-8 rounded-lg flex items-center justify-center font-bold text-xs mt-2 transition {{ $isToday ? 'bg-purple-600 text-white shadow-lg shadow-purple-600/30' : 'text-slate-300' }}">
                                {{ $currentDay->day }}
                            </div>
                            <div class="w-1.5 h-1.5 rounded-full mt-1.5 {{ $hasGame ? 'bg-cyan-500' : 'bg-transparent' }}"></div>
                        </div>
                    @endfor
                </div>
            </div>
        </div>

        <!-- Upcoming Events Section -->
        <div>
            <div class="flex justify-between items-center mb-3">
                <h2 class="text-xs font-bold text-slate-400 uppercase tracking-widest">Event Akan Datang</h2>
                <button onclick="switchTab('schedules')" class="text-xs font-bold text-purple-400 hover:text-purple-300">Lihat Semua</button>
            </div>
            @if($upcomingSchedules->isEmpty())
                <div class="glass-card rounded-2xl p-6 text-center text-slate-500 text-sm">
                    <i class="fa-solid fa-hourglass-empty text-2xl mb-2 text-slate-600"></i>
                    <p>Tiada event akan datang</p>
                </div>
            @else
                <div class="flex gap-4 overflow-x-auto pb-2 -mx-4 px-4 snap-x">
                    @foreach($upcomingSchedules as $upcoming)
                        <div class="glass-card rounded-2xl p-4 w-40 shrink-0 snap-start space-y-3 cursor-pointer hover:border-purple-500/20 transition"
                            @click="selectedSchedule = {{ json_encode($upcoming) }}; proposeScheduleData = {{ json_encode($upcoming) }}; editScheduleData = {{ json_encode($upcoming) }}; {{ session('role') === 'owner' ? 'showEditModal = true' : 'showProposeModal = true' }}">
                            <div class="w-10 h-10 rounded-xl bg-purple-500/10 flex items-center justify-center text-purple-400">
                                <i class="fa-solid fa-sports-esports text-lg"></i>
                            </div>
                            <div>
                                <h3 class="font-bold text-sm text-slate-100 truncate">{{ $upcoming->game_name }}</h3>
                                <p class="text-xs text-purple-400 font-semibold mt-0.5">{{ $upcoming->day }}</p>
                                <p class="text-[10px] text-slate-400 mt-0.5">
                                    {{ \Carbon\Carbon::parse($upcoming->start_time)->format('h:mm A') }}
                                </p>
                            </div>
                        </div>
                    @endforeach
                </div>
            @endif
        </div>

        <!-- Quick Actions Section -->
        <div>
            <h2 class="text-xs font-bold text-slate-400 uppercase tracking-widest mb-3">Tindakan Pantas</h2>
            <div class="grid grid-cols-3 gap-3">
                <button onclick="switchTab('schedules')" class="glass-card rounded-2xl p-4 flex flex-col items-center justify-center text-center gap-2 hover:border-purple-500/20 transition duration-200">
                    <div class="w-10 h-10 rounded-xl bg-purple-500/15 flex items-center justify-center text-purple-400">
                        <i class="fa-solid fa-calendar-days text-lg"></i>
                    </div>
                    <span class="text-xs font-semibold text-slate-300">Semua Jadual</span>
                </button>
                <button onclick="switchTab('requests')" class="glass-card rounded-2xl p-4 flex flex-col items-center justify-center text-center gap-2 hover:border-amber-500/20 transition duration-200">
                    <div class="w-10 h-10 rounded-xl bg-amber-500/15 flex items-center justify-center text-amber-400">
                        <i class="fa-solid fa-code-pull-request text-lg"></i>
                    </div>
                    <span class="text-xs font-semibold text-slate-300">Cadangan</span>
                </button>
                <button onclick="switchTab('history')" class="glass-card rounded-2xl p-4 flex flex-col items-center justify-center text-center gap-2 hover:border-cyan-500/20 transition duration-200">
                    <div class="w-10 h-10 rounded-xl bg-cyan-500/15 flex items-center justify-center text-cyan-400">
                        <i class="fa-solid fa-clock-rotate-left text-lg"></i>
                    </div>
                    <span class="text-xs font-semibold text-slate-300">Sejarah Aktiviti</span>
                </button>
            </div>
        </div>
    </div>

    <!-- ──────────────────────────────────────────────────────────────
         TAB 2: SCHEDULES
         ────────────────────────────────────────────────────────────── -->
    <div id="tab-schedules" class="space-y-6 hidden">
        <div class="flex justify-between items-center">
            <h1 class="text-xl font-bold text-slate-100">Jadual Game</h1>
            @if(session('role') === 'owner')
                <button @click="showAddModal = true" class="flex items-center gap-1.5 px-4 py-2 bg-gradient-to-r from-purple-600 to-blue-600 text-white rounded-xl font-bold text-xs glow-purple">
                    <i class="fa-solid fa-plus"></i> Tambah Jadual
                </button>
            @endif
        </div>

        @if($allSchedules->isEmpty())
            <div class="glass-card rounded-2xl p-12 text-center text-slate-500">
                <i class="fa-solid fa-calendar-days text-4xl mb-3 text-slate-600"></i>
                <p class="text-sm">Tiada jadual dicipta lagi.</p>
                @if(session('role') === 'owner')
                    <button @click="showAddModal = true" class="mt-4 px-4 py-2 bg-purple-600 text-white rounded-xl text-xs font-semibold">Cipta Jadual Pertama</button>
                @endif
            </div>
        @else
            @php
                // Group by day of week index
                $dayOrder = ['Isnin', 'Selasa', 'Rabu', 'Khamis', 'Jumaat', 'Sabtu', 'Ahad'];
                $groupedSchedules = $allSchedules->groupBy('day');
            @endphp
            <div class="space-y-6">
                @foreach($dayOrder as $dayName)
                    @if($groupedSchedules->has($dayName))
                        <div class="space-y-3">
                            <div class="flex items-center gap-2">
                                <div class="w-1 h-4 bg-gradient-to-b from-purple-500 to-blue-500 rounded-full"></div>
                                <h3 class="font-bold text-sm text-slate-300">{{ $dayName }}</h3>
                            </div>
                            @foreach($groupedSchedules[$dayName] as $sch)
                                <div class="glass-card rounded-2xl p-4 flex items-center justify-between gap-4 hover:border-purple-500/20 transition cursor-pointer"
                                    @click="selectedSchedule = {{ json_encode($sch) }}; proposeScheduleData = {{ json_encode($sch) }}; editScheduleData = {{ json_encode($sch) }}; {{ session('role') === 'owner' ? 'showEditModal = true' : 'showProposeModal = true' }}">
                                    <div class="flex items-center gap-3">
                                        <div class="px-2.5 py-1 bg-gradient-to-b from-purple-900/40 to-blue-900/40 rounded-xl text-center min-w-[55px]">
                                            <span class="block text-xs font-bold text-purple-400">
                                                {{ \Carbon\Carbon::parse($sch->start_time)->format('h:i') }}
                                            </span>
                                            <span class="block text-[8px] font-bold text-slate-400 tracking-wider">
                                                {{ \Carbon\Carbon::parse($sch->start_time)->format('A') }}
                                            </span>
                                        </div>
                                        <div>
                                            <h4 class="font-bold text-sm text-slate-100">{{ $sch->game_name }}</h4>
                                            <p class="text-xs text-slate-400 mt-0.5">
                                                {{ \Carbon\Carbon::parse($sch->start_time)->format('h:mm A') }} - {{ \Carbon\Carbon::parse($sch->end_time)->format('h:mm A') }}
                                            </p>
                                        </div>
                                    </div>
                                    <i class="fa-solid fa-chevron-right text-slate-600 text-xs"></i>
                                </div>
                            @endforeach
                        </div>
                    @endif
                @endforeach
            </div>
        @endif
    </div>

    <!-- ──────────────────────────────────────────────────────────────
         TAB 3: CHANGE REQUESTS (TRACK CHANGES)
         ────────────────────────────────────────────────────────────── -->
    <div id="tab-requests" class="space-y-6 hidden">
        <h1 class="text-xl font-bold text-slate-100">
            {{ session('role') === 'owner' ? 'Kelulusan Cadangan' : 'Senarai Cadangan' }}
        </h1>

        @if($changeRequests->isEmpty())
            <div class="glass-card rounded-2xl p-12 text-center text-slate-500">
                <i class="fa-solid fa-code-pull-request text-4xl mb-3 text-slate-600"></i>
                <p class="text-sm">Tiada cadangan pertukaran jadual buat masa ini.</p>
            </div>
        @else
            <div class="space-y-4">
                @foreach($changeRequests as $req)
                    @php
                        $sch = $req->schedule;
                    @endphp
                    <div class="glass-card rounded-2xl p-5 border-l-4 {{ $req->status === 'pending' ? 'border-l-amber-500' : ($req->status === 'accepted' ? 'border-l-green-500' : 'border-l-red-500') }} space-y-4">
                        <!-- Header info -->
                        <div class="flex justify-between items-start gap-4">
                            <div class="flex items-center gap-3">
                                <div class="w-8 h-8 rounded-full bg-slate-800 flex items-center justify-center text-slate-400">
                                    <i class="fa-solid fa-user text-sm"></i>
                                </div>
                                <div>
                                    <span class="block text-xs font-bold text-slate-200">{{ $req->requested_by }}</span>
                                    <span class="block text-[10px] text-slate-400">Dicadangkan pada {{ \Carbon\Carbon::parse($req->created_at)->diffForHumans() }}</span>
                                </div>
                            </div>
                            
                            <!-- Status Badge -->
                            <span class="px-2 py-0.5 rounded-full text-[10px] font-bold tracking-wide uppercase 
                                {{ $req->status === 'pending' ? 'bg-amber-500/10 text-amber-400' : ($req->status === 'accepted' ? 'bg-green-500/10 text-green-400' : 'bg-red-500/10 text-red-400') }}">
                                {{ $req->status }}
                            </span>
                        </div>

                        <!-- Game Name Indicator -->
                        @if($sch)
                            <div class="inline-flex items-center gap-1 text-xs text-purple-400 font-bold bg-purple-500/5 px-2.5 py-1 rounded-lg border border-purple-500/10">
                                <i class="fa-solid fa-sports-esports"></i>
                                <span>{{ $sch->game_name }}</span>
                            </div>
                        @endif

                        <!-- Microsoft Word Track Changes Visual Comparison -->
                        <div class="bg-[#121224] rounded-xl p-4 space-y-3.5 border border-white/5">
                            <h4 class="text-[10px] font-extrabold text-slate-500 uppercase tracking-wider mb-2">Track Changes</h4>
                            
                            @if($req->hasDayChange())
                                <div class="flex flex-col gap-1">
                                    <span class="text-[10px] font-semibold text-slate-500">Hari</span>
                                    <div class="flex items-center gap-2 text-xs flex-wrap">
                                        <span class="bg-red-500/15 text-red-400 px-2 py-0.5 rounded line-through border border-red-500/10">{{ $req->old_day }}</span>
                                        <i class="fa-solid fa-arrow-right text-slate-500 text-[10px]"></i>
                                        <span class="bg-green-500/15 text-green-400 px-2 py-0.5 rounded font-bold border border-green-500/10">{{ $req->new_day }}</span>
                                    </div>
                                </div>
                            @endif

                            @if($req->hasTimeChange())
                                <div class="flex flex-col gap-1">
                                    <span class="text-[10px] font-semibold text-slate-500">Masa</span>
                                    <div class="flex items-center gap-2 text-xs flex-wrap">
                                        <div class="flex items-center gap-1.5 bg-red-500/15 text-red-400 px-2 py-0.5 rounded line-through border border-red-500/10">
                                            <span>{{ \Carbon\Carbon::parse($req->old_start_time)->format('h:mm A') }}</span>
                                            <span>-</span>
                                            <span>{{ \Carbon\Carbon::parse($req->old_end_time)->format('h:mm A') }}</span>
                                        </div>
                                        <i class="fa-solid fa-arrow-right text-slate-500 text-[10px]"></i>
                                        <div class="flex items-center gap-1.5 bg-green-500/15 text-green-400 px-2 py-0.5 rounded font-bold border border-green-500/10">
                                            <span>{{ \Carbon\Carbon::parse($req->new_start_time)->format('h:mm A') }}</span>
                                            <span>-</span>
                                            <span>{{ \Carbon\Carbon::parse($req->new_end_time)->format('h:mm A') }}</span>
                                        </div>
                                    </div>
                                </div>
                            @endif
                        </div>

                        <!-- User Reason -->
                        @if($req->reason)
                            <div class="text-xs text-slate-400 italic bg-white/5 p-3 rounded-xl border border-white/5">
                                <span class="font-bold block text-[10px] text-slate-500 uppercase not-italic tracking-wider mb-1">Catatan Ahli:</span>
                                "{{ $req->reason }}"
                            </div>
                        @endif

                        <!-- Action Approval (Owner & Pending only) -->
                        @if(session('role') === 'owner' && $req->status === 'pending')
                            <div class="flex gap-3 pt-2">
                                <a href="{{ route('requests.review', ['changeRequest' => $req->id, 'action' => 'reject']) }}" 
                                    class="flex-1 py-2.5 bg-red-500/10 hover:bg-red-500/15 border border-red-500/20 text-red-400 hover:text-red-300 font-bold rounded-xl text-xs text-center transition">
                                    <i class="fa-solid fa-xmark mr-1.5"></i> Tolak
                                </a>
                                <a href="{{ route('requests.review', ['changeRequest' => $req->id, 'action' => 'accept']) }}" 
                                    class="flex-1 py-2.5 bg-gradient-to-r from-purple-600 to-blue-600 hover:from-purple-500 hover:to-blue-500 text-white font-bold rounded-xl text-xs text-center transition glow-purple">
                                    <i class="fa-solid fa-check mr-1.5"></i> Terima
                                </a>
                            </div>
                        @endif

                        <!-- Review Info for Member -->
                        @if($req->status !== 'pending' && $req->reviewed_by)
                            <div class="text-[10px] text-slate-500 flex justify-between border-t border-white/5 pt-3">
                                <span>Diluluskan oleh: <b>{{ $req->reviewed_by }}</b></span>
                                <span>{{ \Carbon\Carbon::parse($req->reviewed_at)->translatedFormat('d M, h:i A') }}</span>
                            </div>
                        @endif
                    </div>
                @endforeach
            </div>
        @endif
    </div>

    <!-- ──────────────────────────────────────────────────────────────
         TAB 4: ACTIVITY HISTORY
         ────────────────────────────────────────────────────────────── -->
    <div id="tab-history" class="space-y-6 hidden">
        <h1 class="text-xl font-bold text-slate-100">Sejarah Aktiviti</h1>

        @if($activityLogs->isEmpty())
            <div class="glass-card rounded-2xl p-12 text-center text-slate-500">
                <i class="fa-solid fa-clock-rotate-left text-4xl mb-3 text-slate-600"></i>
                <p class="text-sm">Tiada aktiviti dikesan lagi.</p>
            </div>
        @else
            <div class="relative pl-6 space-y-6 before:absolute before:left-2 before:top-2 before:bottom-2 before:w-0.5 before:bg-white/5">
                @foreach($activityLogs as $log)
                    <div class="relative space-y-2">
                        <!-- Timeline Dot -->
                        <div class="absolute -left-8 w-4 h-4 rounded-full bg-[#1A1A2E] border-2 border-purple-500 flex items-center justify-center text-[8px] z-10">
                            {{ $log->action_icon }}
                        </div>
                        
                        <!-- History Log Card -->
                        <div class="glass-card rounded-xl p-4 space-y-2">
                            <div class="flex justify-between items-start gap-4">
                                <p class="text-xs font-semibold text-slate-100 flex-1 leading-relaxed">
                                    {{ $log->description }}
                                </p>
                                
                                @php
                                    $colorMap = [
                                        'created' => 'bg-green-500/10 text-green-400 border border-green-500/10',
                                        'updated' => 'bg-blue-500/10 text-blue-400 border border-blue-500/10',
                                        'deleted' => 'bg-red-500/10 text-red-400 border border-red-500/10',
                                        'requested' => 'bg-amber-500/10 text-amber-400 border border-amber-500/10',
                                        'accepted' => 'bg-green-500/10 text-green-400 border border-green-500/10',
                                        'rejected' => 'bg-red-500/10 text-red-400 border border-red-500/10',
                                    ];
                                    $actionLabel = [
                                        'created' => 'DICIPTA',
                                        'updated' => 'EDITED',
                                        'deleted' => 'PADAM',
                                        'requested' => 'CADANGAN',
                                        'accepted' => 'DITERIMA',
                                        'rejected' => 'DITOLAK',
                                    ];
                                    $colorClass = $colorMap[$log->action] ?? 'bg-slate-500/10 text-slate-400';
                                    $label = $actionLabel[$log->action] ?? strtoupper($log->action);
                                @endphp
                                <span class="px-2 py-0.5 rounded text-[8px] font-extrabold tracking-wider shrink-0 {{ $colorClass }}">
                                    {{ $label }}
                                </span>
                            </div>

                            @if($log->game_name)
                                <div class="text-[10px] text-purple-400 font-bold flex items-center gap-1">
                                    <i class="fa-solid fa-gamepad"></i> {{ $log->game_name }}
                                </div>
                            @endif

                            <span class="block text-[9px] text-slate-500 pt-1">
                                {{ \Carbon\Carbon::parse($log->datetime)->translatedFormat('d F Y, h:mm A') }}
                            </span>
                        </div>
                    </div>
                @endforeach
            </div>
        @endif
    </div>

    <!-- ──────────────────────────────────────────────────────────────
         TAB 5: PROFILE
         ────────────────────────────────────────────────────────────── -->
    <div id="tab-profile" class="space-y-6 hidden">
        <h1 class="text-xl font-bold text-slate-100">Profil Pengguna</h1>

        <div class="glass-card rounded-2xl p-6 text-center space-y-4">
            <!-- Profile Avatar -->
            <div class="inline-flex items-center justify-center w-20 h-20 rounded-full bg-purple-600/10 border-2 border-purple-500 glow-purple">
                <i class="fa-solid fa-user-ninja text-purple-400 text-3xl"></i>
            </div>
            
            <div>
                <h3 class="text-lg font-bold text-slate-100">{{ session('display_name') }}</h3>
                <span class="px-3 py-1 bg-purple-600/20 text-purple-400 border border-purple-500/20 rounded-full text-xs font-bold uppercase tracking-wider mt-1.5 inline-block">
                    {{ session('role') === 'owner' ? '🛡️ Owner' : '👥 Member' }}
                </span>
            </div>
        </div>

        <!-- System Controls -->
        <div class="glass-card rounded-2xl p-4 space-y-1">
            <h4 class="text-[10px] font-bold text-slate-500 uppercase tracking-widest p-2">Sistem & Peranti</h4>
            
            <!-- Install Prompt for PWA (Conditional visibility via JS) -->
            <button id="pwa-install-btn" style="display: none;" class="w-full flex items-center justify-between p-3 hover:bg-white/5 rounded-xl transition text-left text-slate-300 text-sm">
                <span class="flex items-center gap-3">
                    <i class="fa-solid fa-mobile-screen-button text-purple-400"></i>
                    Install Aplikasi GameSchedule
                </span>
                <i class="fa-solid fa-download text-slate-500 text-xs"></i>
            </button>
            
            <a href="{{ route('reset') }}" class="w-full flex items-center justify-between p-3 hover:bg-red-500/5 rounded-xl transition text-left text-red-400 text-sm">
                <span class="flex items-center gap-3">
                    <i class="fa-solid fa-arrow-right-from-bracket"></i>
                    Tukar Profil / Keluar
                </span>
                <i class="fa-solid fa-chevron-right text-red-950 text-xs"></i>
            </a>
        </div>
    </div>


    <!-- ──────────────────────────────────────────────────────────────
         MODAL: CREATE SCHEDULE (Owner Only)
         ────────────────────────────────────────────────────────────── -->
    <div x-show="showAddModal" class="fixed inset-0 bg-black/80 flex items-center justify-center p-4 z-50 backdrop-blur-sm"
        x-transition x-cloak>
        <div class="glass-card rounded-2xl w-full max-w-md p-6 max-h-[90vh] overflow-y-auto" @click.away="showAddModal = false">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-base font-bold text-slate-100">Tambah Jadual Baru</h3>
                <button @click="showAddModal = false" class="text-slate-500 hover:text-slate-300"><i class="fa-solid fa-xmark text-lg"></i></button>
            </div>

            <form action="{{ route('schedules.store') }}" method="POST" class="space-y-4">
                @csrf
                
                <!-- Game Name -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Nama Game</label>
                    <input type="text" name="game_name" required placeholder="Contoh: Mobile Legends, PUBG..."
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                </div>

                <!-- Day select -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Hari</label>
                    <select name="day" required class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                        <option value="Isnin">Isnin</option>
                        <option value="Selasa">Selasa</option>
                        <option value="Rabu">Rabu</option>
                        <option value="Khamis">Khamis</option>
                        <option value="Jumaat">Jumaat</option>
                        <option value="Sabtu">Sabtu</option>
                        <option value="Ahad">Ahad</option>
                    </select>
                </div>

                <!-- Date picker -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Tarikh</label>
                    <input type="date" name="date" required min="{{ \Carbon\Carbon::today()->format('Y-m-d') }}"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                </div>

                <!-- Start & End Time -->
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-semibold text-slate-400 mb-1.5">Masa Mula</label>
                        <input type="time" name="start_time" required
                            class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-slate-400 mb-1.5">Masa Tamat</label>
                        <input type="time" name="end_time" required
                            class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                    </div>
                </div>

                <!-- Notes -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Catatan (Optional)</label>
                    <textarea name="notes" placeholder="Tambah catatan khas..." rows="2"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500"></textarea>
                </div>

                <!-- Reminder Options -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-2 block">Peringatan (Minit Sebelum)</label>
                    <div class="flex flex-wrap gap-2">
                        @foreach([5, 10, 15, 30, 60] as $min)
                            <label class="inline-flex items-center gap-1.5 px-3 py-1.5 bg-[#121224] hover:bg-purple-900/10 border border-white/5 rounded-lg text-xs cursor-pointer select-none text-slate-300">
                                <input type="checkbox" name="reminders[]" value="{{ $min }}" {{ $min == 15 ? 'checked' : '' }} class="accent-purple-600">
                                <span>{{ $min }} minit</span>
                            </label>
                        @endforeach
                    </div>
                </div>

                <!-- Submit -->
                <button type="submit" class="w-full py-3 bg-gradient-to-r from-purple-600 to-blue-600 text-white font-bold rounded-xl text-xs tracking-wider transition glow-purple">
                    Simpan Jadual
                </button>
            </form>
        </div>
    </div>


    <!-- ──────────────────────────────────────────────────────────────
         MODAL: EDIT / DELETE SCHEDULE (Owner Only)
         ────────────────────────────────────────────────────────────── -->
    <div x-show="showEditModal" class="fixed inset-0 bg-black/80 flex items-center justify-center p-4 z-50 backdrop-blur-sm"
        x-transition x-cloak>
        <div class="glass-card rounded-2xl w-full max-w-md p-6 max-h-[90vh] overflow-y-auto" @click.away="showEditModal = false">
            <div class="flex justify-between items-center mb-6">
                <h3 class="text-base font-bold text-slate-100">Urus Jadual</h3>
                <button @click="showEditModal = false" class="text-slate-500 hover:text-slate-300"><i class="fa-solid fa-xmark text-lg"></i></button>
            </div>

            <!-- Form starts -->
            <form :action="'/schedules/' + editScheduleData.id" method="POST" class="space-y-4">
                @csrf
                @method('PUT')
                
                <!-- Game Name -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Nama Game</label>
                    <input type="text" name="game_name" required x-model="editScheduleData.game_name"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                </div>

                <!-- Day select -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Hari</label>
                    <select name="day" required x-model="editScheduleData.day" class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                        <option value="Isnin">Isnin</option>
                        <option value="Selasa">Selasa</option>
                        <option value="Rabu">Rabu</option>
                        <option value="Khamis">Khamis</option>
                        <option value="Jumaat">Jumaat</option>
                        <option value="Sabtu">Sabtu</option>
                        <option value="Ahad">Ahad</option>
                    </select>
                </div>

                <!-- Date picker -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Tarikh</label>
                    <input type="date" name="date" required x-model="editScheduleData.date"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                </div>

                <!-- Start & End Time -->
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-semibold text-slate-400 mb-1.5">Masa Mula</label>
                        <input type="time" name="start_time" required x-model="editScheduleData.start_time"
                            class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-slate-400 mb-1.5">Masa Tamat</label>
                        <input type="time" name="end_time" required x-model="editScheduleData.end_time"
                            class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                    </div>
                </div>

                <!-- Notes -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Catatan (Optional)</label>
                    <textarea name="notes" x-model="editScheduleData.notes" placeholder="Tambah catatan..." rows="2"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500"></textarea>
                </div>

                <!-- Save changes button -->
                <button type="submit" class="w-full py-3 bg-gradient-to-r from-purple-600 to-blue-600 text-white font-bold rounded-xl text-xs tracking-wider transition glow-purple">
                    Simpan Perubahan
                </button>
            </form>

            <!-- Delete Form -->
            <form :action="'/schedules/' + editScheduleData.id" method="POST" onsubmit="return confirm('Padam jadual game ini? Tindakan ini tidak boleh dibatalkan.')" class="pt-2">
                @csrf
                @method('DELETE')
                <button type="submit" class="w-full py-3 bg-red-500/10 border border-red-500/20 text-red-400 hover:text-red-300 font-bold rounded-xl text-xs transition">
                    <i class="fa-solid fa-trash mr-1.5"></i> Padam Jadual
                </button>
            </form>
        </div>
    </div>


    <!-- ──────────────────────────────────────────────────────────────
         MODAL: PROPOSE CHANGE REQUEST (Member / Guest Mode)
         ────────────────────────────────────────────────────────────── -->
    <div x-show="showProposeModal" class="fixed inset-0 bg-black/80 flex items-center justify-center p-4 z-50 backdrop-blur-sm"
        x-transition x-cloak>
        <div class="glass-card rounded-2xl w-full max-w-md p-6 max-h-[90vh] overflow-y-auto" @click.away="showProposeModal = false">
            <div class="flex justify-between items-center mb-4">
                <h3 class="text-base font-bold text-slate-100">Cadangkan Perubahan</h3>
                <button @click="showProposeModal = false" class="text-slate-500 hover:text-slate-300"><i class="fa-solid fa-xmark text-lg"></i></button>
            </div>

            <!-- Original Schedule Info header inside modal -->
            <div class="bg-[#121224] rounded-xl p-3.5 border border-white/5 mb-5 space-y-1">
                <span class="text-[9px] font-extrabold text-slate-500 uppercase tracking-wider block">Jadual Asal</span>
                <span class="block text-sm font-bold text-purple-400" x-text="proposeScheduleData.game_name"></span>
                <span class="block text-xs text-slate-300">
                    <span x-text="proposeScheduleData.day"></span> • 
                    <span x-text="proposeScheduleData.start_time"></span> - 
                    <span x-text="proposeScheduleData.end_time"></span>
                </span>
            </div>

            <form :action="'/schedules/' + proposeScheduleData.id + '/propose'" method="POST" class="space-y-4">
                @csrf
                
                <!-- Day selection -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Hari Baru</label>
                    <select name="new_day" required x-model="proposeScheduleData.day" class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                        <option value="Isnin">Isnin</option>
                        <option value="Selasa">Selasa</option>
                        <option value="Rabu">Rabu</option>
                        <option value="Khamis">Khamis</option>
                        <option value="Jumaat">Jumaat</option>
                        <option value="Sabtu">Sabtu</option>
                        <option value="Ahad">Ahad</option>
                    </select>
                </div>

                <!-- Date Selection -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Tarikh Baru</label>
                    <input type="date" name="new_date" required x-model="proposeScheduleData.date" min="{{ \Carbon\Carbon::today()->format('Y-m-d') }}"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                </div>

                <!-- Start & End Time selection -->
                <div class="grid grid-cols-2 gap-4">
                    <div>
                        <label class="block text-xs font-semibold text-slate-400 mb-1.5">Masa Mula Baru</label>
                        <input type="time" name="new_start_time" required x-model="proposeScheduleData.start_time"
                            class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                    </div>
                    <div>
                        <label class="block text-xs font-semibold text-slate-400 mb-1.5">Masa Tamat Baru</label>
                        <input type="time" name="new_end_time" required x-model="proposeScheduleData.end_time"
                            class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500">
                    </div>
                </div>

                <!-- Propose Reason -->
                <div>
                    <label class="block text-xs font-semibold text-slate-400 mb-1.5">Sebab Penukaran (Optional)</label>
                    <textarea name="reason" x-model="proposeScheduleData.reason" placeholder="Berikan sebab penukaran untuk rujukan Owner..." rows="2"
                        class="w-full bg-[#121224] border border-white/5 rounded-xl py-3 px-4 text-slate-100 text-xs focus:outline-none focus:border-purple-500"></textarea>
                </div>

                <!-- Submit propose -->
                <button type="submit" class="w-full py-3.5 bg-gradient-to-r from-purple-600 to-blue-600 text-white font-bold rounded-xl text-xs tracking-wider transition glow-purple">
                    <i class="fa-solid fa-paper-plane mr-1.5"></i> Hantar Cadangan
                </button>
            </form>
        </div>
    </div>

</div>

<!-- Service worker install prompt listener -->
<script>
    let deferredPrompt;
    const installBtn = document.getElementById('pwa-install-btn');

    window.addEventListener('beforeinstallprompt', (e) => {
        // Prevent the mini-infobar from appearing on mobile
        e.preventDefault();
        // Stash the event so it can be triggered later.
        deferredPrompt = e;
        // Update UI notify the user they can install the PWA
        if (installBtn) {
            installBtn.style.display = 'flex';
        }
    });

    if (installBtn) {
        installBtn.addEventListener('click', async () => {
            if (!deferredPrompt) return;
            // Show the install prompt
            deferredPrompt.prompt();
            // Wait for the user to respond to the prompt
            const { outcome } = await deferredPrompt.userChoice;
            console.log(`User response to the install prompt: ${outcome}`);
            // We've used the prompt, and can't use it again
            deferredPrompt = null;
            // Hide the button
            installBtn.style.display = 'none';
        });
    }
</script>
@endsection
