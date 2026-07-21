class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'GameSchedule';
  static const String appTagline = 'Urus jadual permainan bersama';

  // Onboarding
  static const String welcome = 'Selamat Datang!';
  static const String enterName = 'Masukkan nama paparan anda';
  static const String nameHint = 'Contoh: Ali, Ahmad, Zara...';
  static const String selectRole = 'Pilih peranan anda';
  static const String roleOwner = 'Owner';
  static const String roleMember = 'Member';
  static const String roleOwnerDesc = 'Cipta & urus jadual, luluskan perubahan';
  static const String roleMemberDesc = 'Lihat jadual & cadangkan perubahan';
  static const String getStarted = 'Mula Sekarang';
  static const String nameRequired = 'Nama diperlukan';
  static const String nameTooShort = 'Nama terlalu pendek (min 2 aksara)';

  // Dashboard
  static const String dashboard = 'Dashboard';
  static const String todaySchedule = 'Jadual Hari Ini';
  static const String weeklySchedule = 'Jadual Mingguan';
  static const String upcomingEvents = 'Event Akan Datang';
  static const String pendingReminders = 'Peringatan';
  static const String noScheduleToday = 'Tiada jadual hari ini';
  static const String noUpcoming = 'Tiada event akan datang';

  // Schedule
  static const String schedules = 'Jadual';
  static const String addSchedule = 'Tambah Jadual';
  static const String editSchedule = 'Edit Jadual';
  static const String deleteSchedule = 'Padam Jadual';
  static const String gameName = 'Nama Game';
  static const String gameNameHint = 'Contoh: Mobile Legends, PUBG...';
  static const String day = 'Hari';
  static const String date = 'Tarikh';
  static const String startTime = 'Masa Mula';
  static const String endTime = 'Masa Tamat';
  static const String notes = 'Catatan (Optional)';
  static const String notesHint = 'Tambah catatan...';
  static const String reminder = 'Peringatan';
  static const String saveSchedule = 'Simpan Jadual';
  static const String deleteConfirm = 'Padam jadual ini?';
  static const String deleteWarning = 'Tindakan ini tidak boleh dibatalkan.';
  static const String cancel = 'Batal';
  static const String delete = 'Padam';
  static const String confirm = 'Sahkan';
  static const String noSchedules = 'Tiada jadual lagi';
  static const String addFirstSchedule = 'Tambah jadual pertama anda';

  // Days
  static const List<String> days = [
    'Ahad',
    'Isnin',
    'Selasa',
    'Rabu',
    'Khamis',
    'Jumaat',
    'Sabtu',
  ];

  // Reminder options
  static const List<int> reminderMinutes = [5, 10, 15, 30, 60];

  // Change Request
  static const String changeRequest = 'Cadangan Perubahan';
  static const String changeRequests = 'Cadangan';
  static const String pendingRequests = 'Menunggu Kelulusan';
  static const String suggestChange = 'Cadangkan Perubahan';
  static const String reason = 'Sebab (Optional)';
  static const String reasonHint = 'Kenapa anda ingin menukar?';
  static const String submitRequest = 'Hantar Cadangan';
  static const String acceptRequest = 'Terima';
  static const String rejectRequest = 'Tolak';
  static const String requestedBy = 'Dicadangkan oleh';
  static const String requestedAt = 'Pada';
  static const String pendingBy = 'Pending by';
  static const String statusPending = 'Menunggu';
  static const String statusAccepted = 'Diterima';
  static const String statusRejected = 'Ditolak';
  static const String noPendingRequests = 'Tiada cadangan menunggu';
  static const String requestSubmitted = 'Cadangan telah dihantar';
  static const String requestAccepted = 'Cadangan diterima. Jadual dikemas kini.';
  static const String requestRejected = 'Cadangan ditolak.';
  static const String memberCannotEdit =
      'Hanya Owner boleh mengubah jadual terus. Cuba cadangkan perubahan.';

  // Activity History
  static const String activityHistory = 'Sejarah Aktiviti';
  static const String noActivity = 'Tiada sejarah aktiviti';
  static const String approvedBy = 'Diluluskan oleh';

  // Notifications
  static const String notifChannelId = 'game_schedule_channel';
  static const String notifChannelName = 'Game Schedule Reminders';
  static const String notifChannelDesc =
      'Notifikasi peringatan jadual permainan';

  // Errors
  static const String errorGeneral = 'Ralat berlaku. Cuba lagi.';
  static const String errorFirestore = 'Gagal menyambung ke pangkalan data.';
  static const String errorNotif = 'Gagal menjadualkan notifikasi.';

  // General
  static const String save = 'Simpan';
  static const String edit = 'Edit';
  static const String close = 'Tutup';
  static const String yes = 'Ya';
  static const String no = 'Tidak';
  static const String loading = 'Memuatkan...';
  static const String retry = 'Cuba Lagi';
  static const String unknown = 'Tidak diketahui';
}
