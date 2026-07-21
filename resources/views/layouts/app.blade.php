<!DOCTYPE html>
<html lang="ms" class="h-full bg-[#0F0F1A]">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
    <title>{{ $title ?? 'GameSchedule' }}</title>

    <!-- PWA Settings -->
    <link rel="manifest" href="/manifest.json">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <meta name="apple-mobile-web-app-title" content="GameSchedule">
    <link rel="apple-touch-icon" href="https://img.icons8.com/color/192/000000/console.png">

    <!-- Tailwind CSS v3/v4 CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        purple: {
                            950: '#0F0F1A',
                            900: '#16162D',
                        },
                        slate: {
                            950: '#08080F',
                        }
                    },
                    fontFamily: {
                        sans: ['Instrument Sans', 'ui-sans-serif', 'system-ui', 'sans-serif'],
                    }
                }
            }
        }
    </script>
    {{-- @vite(['resources/css/app.css', 'resources/js/app.js']) --}}

    <!-- Font Awesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- Alpine.js (Optional but great for interaction/modals) -->
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>

        /* Hide Alpine x-cloak elements until Alpine loads */
        [x-cloak] { display: none !important; }

        /* Custom scrollbar */
        ::-webkit-scrollbar { width: 6px; height: 6px; }
        ::-webkit-scrollbar-track { background: #0F0F1A; }
        ::-webkit-scrollbar-thumb { background: #7C3AED; border-radius: 3px; }

        /* Glassmorphism card */
        .glass-card {
            background: rgba(26, 26, 46, 0.6);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border: 1px solid rgba(255, 255, 255, 0.08);
        }
        .glow-purple { box-shadow: 0 0 25px rgba(124, 58, 237, 0.3); }
        .glow-blue   { box-shadow: 0 0 25px rgba(37, 99, 235, 0.3); }

        /* Tab animation */
        .tab-enter { animation: tabIn 0.2s ease-out; }
        @keyframes tabIn {
            from { opacity: 0; transform: translateY(6px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* Dark input date/time picker */
        input[type="date"], input[type="time"] { color-scheme: dark; }
    </style>


</head>
<body class="h-full text-slate-100 flex flex-col justify-between selection:bg-purple-600 selection:text-white overflow-x-hidden">
    
    <!-- Background Gradients -->
    <div class="fixed inset-0 -z-50 bg-[#0F0F1A]">
        <div class="absolute top-[-10%] left-[-10%] w-[50%] h-[50%] rounded-full bg-purple-900/20 blur-[120px]"></div>
        <div class="absolute bottom-[-10%] right-[-10%] w-[50%] h-[50%] rounded-full bg-blue-900/20 blur-[120px]"></div>
    </div>

    <!-- Main Content Container -->
    <main class="flex-1 w-full max-w-md mx-auto px-4 pt-6 pb-24 overflow-y-auto">
        @yield('content')
    </main>

    <!-- Bottom Navigation Bar (Hidden on onboarding) -->
    @if(session()->has('display_name'))
        <nav class="fixed bottom-0 left-0 right-0 max-w-md mx-auto bg-[#1A1A2E]/95 backdrop-blur-md border-t border-white/5 py-2 px-6 flex justify-around items-center z-40 rounded-t-2xl shadow-[0_-4px_24px_rgba(0,0,0,0.5)]">
            <a href="#dashboard" onclick="switchTab('dashboard')" id="nav-dashboard" class="flex flex-col items-center text-purple-500 font-semibold transition duration-200">
                <i class="fa-solid fa-gamepad text-xl mb-1"></i>
                <span class="text-xs">Dashboard</span>
            </a>
            <a href="#schedules" onclick="switchTab('schedules')" id="nav-schedules" class="flex flex-col items-center text-slate-400 hover:text-purple-400 transition duration-200">
                <i class="fa-solid fa-calendar-days text-xl mb-1"></i>
                <span class="text-xs">Jadual</span>
            </a>
            <a href="#requests" onclick="switchTab('requests')" id="nav-requests" class="flex flex-col items-center text-slate-400 hover:text-purple-400 transition duration-200 relative">
                <i class="fa-solid fa-code-pull-request text-xl mb-1"></i>
                <span class="text-xs">Cadangan</span>
                @if(isset($pendingCount) && $pendingCount > 0 && session('role') === 'owner')
                    <span class="absolute -top-1 -right-2 bg-amber-500 text-black text-[9px] font-extrabold w-4 h-4 rounded-full flex items-center justify-center animate-pulse">
                        {{ $pendingCount }}
                    </span>
                @endif
            </a>
            <a href="#history" onclick="switchTab('history')" id="nav-history" class="flex flex-col items-center text-slate-400 hover:text-purple-400 transition duration-200">
                <i class="fa-solid fa-clock-rotate-left text-xl mb-1"></i>
                <span class="text-xs">Sejarah</span>
            </a>
            <a href="#profile" onclick="switchTab('profile')" id="nav-profile" class="flex flex-col items-center text-slate-400 hover:text-purple-400 transition duration-200">
                <i class="fa-solid fa-circle-user text-xl mb-1"></i>
                <span class="text-xs">Profil</span>
            </a>
        </nav>
    @endif

    <!-- PWA Installation & Service Worker registration -->
    <script>
        if ('serviceWorker' in navigator) {
            window.addEventListener('load', () => {
                navigator.serviceWorker.register('/sw.js')
                    .then(reg => console.log('Service Worker registered!', reg))
                    .catch(err => console.log('Service Worker registration failed: ', err));
            });
        }

        // Tab Switcher logic for Single Page Dashboard layout
        function switchTab(tabId) {
            const tabs = ['dashboard', 'schedules', 'requests', 'history', 'profile'];
            tabs.forEach(t => {
                const element = document.getElementById('tab-' + t);
                const navLink = document.getElementById('nav-' + t);
                
                if (element) {
                    if (t === tabId) {
                        element.classList.remove('hidden');
                    } else {
                        element.classList.add('hidden');
                    }
                }
                
                if (navLink) {
                    if (t === tabId) {
                        navLink.classList.remove('text-slate-400');
                        navLink.classList.add('text-purple-500', 'font-semibold');
                    } else {
                        navLink.classList.remove('text-purple-500', 'font-semibold');
                        navLink.classList.add('text-slate-400');
                    }
                }
            });

            // Update URL hash
            window.location.hash = tabId;
        }

        // Check hash on page load
        window.addEventListener('DOMContentLoaded', () => {
            const hash = window.location.hash.replace('#', '');
            if (hash && ['dashboard', 'schedules', 'requests', 'history', 'profile'].includes(hash)) {
                switchTab(hash);
            }
        });
    </script>
</body>
</html>
