import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:joints_doctor/core/models/notification_model.dart';
import 'package:joints_doctor/core/services/notifications_service.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';
import 'package:joints_doctor/features/reminders/add_reminder_page.dart';
import 'package:joints_doctor/features/reminders/edit_reminder_page.dart';
class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});
  @override
  State<RemindersPage> createState() => _RemindersPageState();
}
class _RemindersPageState extends State<RemindersPage> {
  List<NotificationModel> _notifications = [];
  final _notificationService = NotificationsService();
  // animation / timing config
  final int itemStaggerMs = 70;
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }
  void _loadNotifications() {
    setState(() {
      _notifications = StorageService.getAllNotifications();
      // Sort by time (hour, minute)
      _notifications.sort((a, b) {
        final cmp = a.hour.compareTo(b.hour);
        if (cmp != 0) return cmp;
        return a.minute.compareTo(b.minute);
      });
    });
  }
  Future<void> _deleteNotification(NotificationModel notification) async {
    try {
      await _notificationService.cancelNotification(notification.id);
      _loadNotifications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('تم حذف المنبه',
              style: GoogleFonts.cairo(color: Colors.white)),
          backgroundColor: ColorManager.green,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('خطأ أثناء حذف المنبه: $e',
              style: GoogleFonts.cairo(color: Colors.white)),
          backgroundColor: Colors.red,
        ));
      }
    }
  }
  // Animated push helper (consistent with HomePage animation)
  void _push(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, animation, __) =>
            FadeTransition(opacity: animation, child: page),
        transitionsBuilder: (_, animation, __, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeOut);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position:
                  Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
                      .animate(curved),
              child: ScaleTransition(
                  scale: Tween<double>(begin: 0.99, end: 1.0).animate(curved),
                  child: child),
            ),
          );
        },
      ),
    );
  }
  Future<void> _navigateToAddReminder() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddReminderPage()),
    );
    if (result == true) _loadNotifications();
  }
  Future<void> _navigateToEditReminder(NotificationModel notification) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => EditReminderPage(notification: notification)),
    );
    if (result == true) _loadNotifications();
  }
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final double titleSize = (w * 0.055).clamp(18.0, 24.0);
    final subtitleSize = (w * 0.04).clamp(14.0, 18.0);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Column(
          children: [
            // header (gradient + back arrow)
            // header
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                  top: safeTop + 12, bottom: 16, left: 16, right: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [ColorManager.blue, ColorManager.ligthBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18)),
                boxShadow: [
                  BoxShadow(
                      color: ColorManager.blue.withOpacity(0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 6))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('المنبهات المجدولة',
                              style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('قم بإدارة منبهاتك هنا',
                              style: GoogleFonts.cairo(
                                  color: Colors.white70,
                                  fontSize: subtitleSize)),
                        ]),
                  ),
                  // back button (RTL)
                  Material(
                    color: Colors.white.withOpacity(0.12),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                          padding: const EdgeInsets.all(10),
                          child: Icon(Icons.arrow_forward,
                              color: Colors.white, size: w * 0.06)),
                    ),
                  ).animate().fadeIn().scale(),
                ],
              ),
            ),
            // body
            Expanded(
              child: _notifications.isEmpty
                  ? _EmptyReminders(onAdd: _navigateToAddReminder)
                  : RefreshIndicator(
                      onRefresh: () async => _loadNotifications(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 12),
                        itemCount: _notifications.length,
                        itemBuilder: (context, index) {
                          final note = _notifications[index];
                          final delay = itemStaggerMs * index;
                          return Animate(
                            effects: [
                              FadeEffect(
                                  delay: Duration(milliseconds: delay),
                                  duration: 360.ms),
                              MoveEffect(
                                  begin: const Offset(0, 8),
                                  delay: Duration(milliseconds: delay),
                                  duration: 360.ms),
                            ],
                            child: _ReminderCard(
                              notification: note,
                              onEdit: () => _navigateToEditReminder(note),
                              onDelete: () => _confirmDelete(note),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: ColorManager.green,
          onPressed: _navigateToAddReminder,
          child: const Icon(Icons.add, color: Colors.white),
          tooltip: 'إضافة منبه جديد',
        ),
      ),
    );
  }
  void _confirmDelete(NotificationModel note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('حذف المنبه',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          content: Text('هل أنت متأكد من حذف المنبه "${note.title}"؟',
              style: GoogleFonts.cairo()),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('إلغاء', style: GoogleFonts.cairo())),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text('حذف', style: GoogleFonts.cairo())),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await _deleteNotification(note);
    }
  }
}
class _EmptyReminders extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyReminders({Key? key, required this.onAdd}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.alarm_add, size: w * 0.18, color: ColorManager.ligthBlue),
          const SizedBox(height: 12),
          Text('لا توجد منبهات مجدولة',
              style: GoogleFonts.cairo(
                  fontSize: 16, color: ColorManager.ligthBlue)),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text('إضافة منبه',
                style: GoogleFonts.cairo(color: Colors.white)),
            style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.ligthBlue),
          ).animate().fadeIn().scale(),
        ],
      ),
    );
  }
}
/// Card for a single notification in the list
class _ReminderCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _ReminderCard({
    Key? key,
    required this.notification,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final timeSize = (w * 0.055).clamp(16.0, 24.0);
    final subtitleSize = (w * 0.035).clamp(12.0, 14.0);
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Title + body
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title.length > 20
                          ? '${notification.title.substring(0, 20)}...'
                          : notification.title,
                      style: GoogleFonts.cairo(
                          fontSize: 16, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(notification.body,
                        style: GoogleFonts.cairo(
                            fontSize: subtitleSize, color: Colors.grey[800]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    if (notification.selectedDaysInArabic.isNotEmpty)
                      Text(
                          'أيام: ${notification.selectedDaysInArabic.join(', ')}',
                          style: GoogleFonts.cairo(
                              fontSize: 12, color: ColorManager.blue)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Time & actions (trailing in RTL)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(notification.formattedTime,
                      style: GoogleFonts.cairo(
                          fontSize: timeSize,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          onPressed: onEdit,
                          icon: Icon(Icons.edit, color: ColorManager.blue)),
                      IconButton(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete, color: Colors.red)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}