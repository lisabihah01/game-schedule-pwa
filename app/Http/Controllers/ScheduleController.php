<?php

namespace App\Http\Controllers;

use App\Models\Schedule;
use App\Models\ChangeRequest;
use App\Models\ActivityLog;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class ScheduleController extends Controller
{
    /**
     * Display the dashboard view with schedules, pending requests, and activity logs.
     */
    public function index(Request $request)
    {
        if (!$request->session()->has('display_name')) {
            return redirect()->route('onboarding');
        }

        $todayName = Carbon::now()->locale('ms')->dayName; // e.g. Isnin, Selasa
        
        // Match day name from standard list
        $daysMs = [
            'Monday' => 'Isnin',
            'Tuesday' => 'Selasa',
            'Wednesday' => 'Rabu',
            'Thursday' => 'Khamis',
            'Friday' => 'Jumaat',
            'Saturday' => 'Sabtu',
            'Sunday' => 'Ahad',
        ];
        $currentDayNameEn = Carbon::now()->englishDayOfWeek;
        $todayName = $daysMs[$currentDayNameEn] ?? 'Isnin';

        // 1. Today's Schedules
        $todaySchedules = Schedule::where('day', $todayName)
            ->orderBy('start_time')
            ->get();

        // 2. Weekly Calendar data
        // Get all schedules to put a dot indicator on calendar days
        $allSchedules = Schedule::all();
        
        // 3. Upcoming Events (Date >= today, limit 10)
        $upcomingSchedules = Schedule::where('date', '>=', Carbon::today()->format('Y-m-d'))
            ->orderBy('date')
            ->orderBy('start_time')
            ->limit(10)
            ->get();

        // 4. Pending requests for owner or history for member
        $pendingCount = 0;
        if ($request->session()->get('role') === 'owner') {
            $pendingCount = ChangeRequest::where('status', 'pending')->count();
            $changeRequests = ChangeRequest::with('schedule')
                ->where('status', 'pending')
                ->orderBy('created_at', 'desc')
                ->get();
        } else {
            $changeRequests = ChangeRequest::with('schedule')
                ->orderBy('created_at', 'desc')
                ->limit(20)
                ->get();
        }

        // 5. Activity History (Latest 50 logs)
        $activityLogs = ActivityLog::orderBy('datetime', 'desc')
            ->limit(50)
            ->get();

        return view('dashboard', compact(
            'todaySchedules',
            'upcomingSchedules',
            'changeRequests',
            'activityLogs',
            'allSchedules',
            'pendingCount'
        ));
    }

    /**
     * Create a new schedule (Owner direct save).
     */
    public function store(Request $request)
    {
        if ($request->session()->get('role') !== 'owner') {
            return back()->with('error', 'Hanya Owner sahaja dibenarkan membuat jadual.');
        }

        $request->validate([
            'game_name' => 'required|string|max:100',
            'day' => 'required|string',
            'date' => 'required|date|after_or_equal:today',
            'start_time' => 'required',
            'end_time' => 'required',
            'notes' => 'nullable|string|max:500',
            'reminders' => 'nullable|array',
        ]);

        $schedule = Schedule::create([
            'game_name' => $request->input('game_name'),
            'day' => $request->input('day'),
            'date' => $request->input('date'),
            'start_time' => $request->input('start_time'),
            'end_time' => $request->input('end_time'),
            'notes' => $request->input('notes'),
            'reminders' => $request->input('reminders', []),
            'owner_id' => $request->session()->get('user_id'),
        ]);

        ActivityLog::create([
            'username' => $request->session()->get('display_name'),
            'action' => 'created',
            'description' => $request->session()->get('display_name') . ' mencipta jadual game ' . $schedule->game_name,
            'schedule_id' => $schedule->id,
            'game_name' => $schedule->game_name,
            'datetime' => now(),
        ]);

        return back()->with('success', 'Jadual game ' . $schedule->game_name . ' berjaya dicipta!');
    }

    /**
     * Update an existing schedule directly (Owner only).
     */
    public function update(Request $request, Schedule $schedule)
    {
        if ($request->session()->get('role') !== 'owner') {
            return back()->with('error', 'Hanya Owner sahaja dibenarkan mengedit jadual secara terus.');
        }

        $request->validate([
            'game_name' => 'required|string|max:100',
            'day' => 'required|string',
            'date' => 'required|date',
            'start_time' => 'required',
            'end_time' => 'required',
            'notes' => 'nullable|string|max:500',
            'reminders' => 'nullable|array',
        ]);

        $schedule->update([
            'game_name' => $request->input('game_name'),
            'day' => $request->input('day'),
            'date' => $request->input('date'),
            'start_time' => $request->input('start_time'),
            'end_time' => $request->input('end_time'),
            'notes' => $request->input('notes'),
            'reminders' => $request->input('reminders', []),
        ]);

        ActivityLog::create([
            'username' => $request->session()->get('display_name'),
            'action' => 'updated',
            'description' => $request->session()->get('display_name') . ' mengemaskini jadual game ' . $schedule->game_name,
            'schedule_id' => $schedule->id,
            'game_name' => $schedule->game_name,
            'datetime' => now(),
        ]);

        return back()->with('success', 'Jadual game ' . $schedule->game_name . ' berjaya dikemas kini!');
    }

    /**
     * Delete a schedule (Owner only).
     */
    public function destroy(Request $request, Schedule $schedule)
    {
        if ($request->session()->get('role') !== 'owner') {
            return back()->with('error', 'Hanya Owner sahaja dibenarkan memadam jadual.');
        }

        $gameName = $schedule->game_name;
        $scheduleId = $schedule->id;
        $schedule->delete();

        ActivityLog::create([
            'username' => $request->session()->get('display_name'),
            'action' => 'deleted',
            'description' => $request->session()->get('display_name') . ' memadam jadual game ' . $gameName,
            'schedule_id' => $scheduleId,
            'game_name' => $gameName,
            'datetime' => now(),
        ]);

        return back()->with('success', 'Jadual game ' . $gameName . ' berjaya dipadam!');
    }

    /**
     * Submit a Suggestion / Change Request (Member or Owner).
     */
    public function suggestChange(Request $request, Schedule $schedule)
    {
        $request->validate([
            'new_day' => 'required|string',
            'new_date' => 'required|date',
            'new_start_time' => 'required',
            'new_end_time' => 'required',
            'reason' => 'nullable|string|max:500',
        ]);

        // Create the pending request
        $changeRequest = ChangeRequest::create([
            'schedule_id' => $schedule->id,
            'old_start_time' => $schedule->start_time,
            'new_start_time' => $request->input('new_start_time'),
            'old_end_time' => $schedule->end_time,
            'new_end_time' => $request->input('new_end_time'),
            'old_day' => $schedule->day,
            'new_day' => $request->input('new_day'),
            'old_date' => $schedule->date->format('Y-m-d'),
            'new_date' => $request->input('new_date'),
            'requested_by' => $request->session()->get('display_name'),
            'reason' => $request->input('reason'),
            'status' => 'pending',
        ]);

        ActivityLog::create([
            'username' => $request->session()->get('display_name'),
            'action' => 'requested',
            'description' => $request->session()->get('display_name') . ' mencadangkan perubahan jadual untuk ' . $schedule->game_name,
            'schedule_id' => $schedule->id,
            'game_name' => $schedule->game_name,
            'datetime' => now(),
        ]);

        return back()->with('success', 'Cadangan perubahan berjaya dihantar kepada Owner!');
    }

    /**
     * Review/Approve/Reject change request.
     */
    public function reviewChangeRequest(Request $request, ChangeRequest $changeRequest, $action)
    {
        if ($request->session()->get('role') !== 'owner') {
            return back()->with('error', 'Hanya Owner sahaja dibenarkan meluluskan/menolak cadangan perubahan.');
        }

        if ($changeRequest->status !== 'pending') {
            return back()->with('error', 'Cadangan ini telah pun diproses.');
        }

        $schedule = $changeRequest->schedule;
        $reviewerName = $request->session()->get('display_name');

        if ($action === 'accept') {
            // Apply changes to the schedule
            $schedule->update([
                'day' => $changeRequest->new_day,
                'date' => $changeRequest->new_date,
                'start_time' => $changeRequest->new_start_time,
                'end_time' => $changeRequest->new_end_time,
            ]);

            $changeRequest->update([
                'status' => 'accepted',
                'reviewed_by' => $reviewerName,
                'reviewed_at' => now(),
            ]);

            ActivityLog::create([
                'username' => $reviewerName,
                'action' => 'accepted',
                'description' => $reviewerName . ' meluluskan cadangan pertukaran masa ' . $changeRequest->requested_by . ' untuk ' . $schedule->game_name,
                'schedule_id' => $schedule->id,
                'game_name' => $schedule->game_name,
                'datetime' => now(),
            ]);

            return back()->with('success', 'Cadangan perubahan diterima! Jadual game telah dikemas kini.');
        } elseif ($action === 'reject') {
            $changeRequest->update([
                'status' => 'rejected',
                'reviewed_by' => $reviewerName,
                'reviewed_at' => now(),
            ]);

            ActivityLog::create([
                'username' => $reviewerName,
                'action' => 'rejected',
                'description' => $reviewerName . ' menolak cadangan pertukaran masa ' . $changeRequest->requested_by . ' untuk ' . $schedule->game_name,
                'schedule_id' => $schedule->id,
                'game_name' => $schedule->game_name,
                'datetime' => now(),
            ]);

            return back()->with('success', 'Cadangan perubahan ditolak. Jadual kekal asal.');
        }

        return back()->with('error', 'Tindakan tidak sah.');
    }
}
