// lib/src/pages/add_reminder_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:joints_doctor/core/services/notifications_service.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';
import 'package:joints_doctor/features/reminders/widgets/alarm_time_picker.dart';

class AddReminderPage extends StatefulWidget {
  const AddReminderPage({super.key});

  @override
  State<AddReminderPage> createState() => _AddReminderPageState();
}

class _AddReminderPageState extends State<AddReminderPage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  int _selectedHour24 = 12;
  int _selectedMinute = 0;
  final List<bool> _selectedDays = List.filled(7, false);

  // Full Arabic day names and short names (used on narrow screens)
  final List<String> _arabicDaysFull = [
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت'
  ];
  final List<String> _arabicDaysShort = [
    'أح',
    'إث',
    'ثل',
    'أر',
    'خم',
    'جم',
    'سب'
  ];

  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _toggleDay(int index) =>
      setState(() => _selectedDays[index] = !_selectedDays[index]);

  Future<void> _saveReminder() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('يرجى إدخال عنوان للمنبه', style: GoogleFonts.cairo()),
        backgroundColor: Colors.red,
      ));
      return;
    }

    try {
      setState(() => _saving = true);
      await NotificationsService().scheduleNotification(
        context: context,
        title: title,
        body: _bodyController.text.trim(),
        hour: _selectedHour24,
        minute: _selectedMinute,
        weekdays: _selectedDays,
      );

      // success snackbar (green) then pop with true
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('تم حفظ المنبه',
            style: GoogleFonts.cairo(color: Colors.white)),
        backgroundColor: ColorManager.green,
        duration: const Duration(milliseconds: 700),
      ));

      await Future.delayed(const Duration(milliseconds: 350));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      final short = e.toString().split('\n').first;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('حدث خطأ: $short', style: GoogleFonts.cairo()),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final headerTitleSize = (w * 0.055).clamp(18.0, 24.0);

    // decide labels: use short labels on narrow screens
    final useShortLabels = w < 360;
    final labels = useShortLabels ? _arabicDaysShort : _arabicDaysFull;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Column(
          children: [
            // top header (matches app visual identity)
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                  top: safeTop + 12, bottom: 14, left: 16, right: 16),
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
                      child: Text('إضافة منبه جديد',
                          style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: headerTitleSize,
                              fontWeight: FontWeight.bold))),
                  Material(
                    color: Colors.white.withOpacity(0.12),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                          padding: const EdgeInsets.all(8),
                          child: Icon(Icons.arrow_forward,
                              color: Colors.white, size: w * 0.06)),
                    ),
                  ).animate().fadeIn().scale(),
                ],
              ),
            ),

            // form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    TextField(
                      controller: _titleController,
                      style: GoogleFonts.cairo(),
                      decoration: InputDecoration(
                        labelText: 'العنوان',
                        labelStyle: GoogleFonts.cairo(),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.02),

                    const SizedBox(height: 12),

                    // Body (auto expands slightly)
                    ConstrainedBox(
                      constraints:
                          const BoxConstraints(minHeight: 48, maxHeight: 220),
                      child: TextField(
                        controller: _bodyController,
                        style: GoogleFonts.cairo(),
                        decoration: InputDecoration(
                          labelText: 'الوصف',
                          labelStyle: GoogleFonts.cairo(),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        maxLines: null,
                      ),
                    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.02),

                    const SizedBox(height: 18),

                    // Time picker
                    Text('وقت المنبه:',
                            style:
                                GoogleFonts.cairo(fontWeight: FontWeight.bold))
                        .animate()
                        .fadeIn(),
                    const SizedBox(height: 8),
                    AlarmTimePicker(
                      initialHour: 12,
                      initialMinute: 0,
                      initialIsAm: true,
                      onTimeChanged: (hour24, minute) {
                        // Only update if values have changed
                        if (hour24 != _selectedHour24 ||
                            minute != _selectedMinute) {
                          setState(() {
                            _selectedHour24 = hour24;
                            _selectedMinute = minute;
                          });
                        }
                      },
                    ).animate().fadeIn(duration: 400.ms),

                    const SizedBox(height: 18),

                    // Days label
                    Text('أيام المنبه:',
                            style:
                                GoogleFonts.cairo(fontWeight: FontWeight.bold))
                        .animate()
                        .fadeIn(),
                    const SizedBox(height: 8),

                    // SINGLE LINE days — horizontal scroll if not enough room.
                    SizedBox(
                      height: (w * 0.12).clamp(44.0, 70.0),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(7, (index) {
                            final selected = _selectedDays[index];
                            final dayFont = (w * 0.03).clamp(11.0, 14.0);
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: GestureDetector(
                                onTap: () => _toggleDay(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  width: (w * 0.12).clamp(44.0, 70.0),
                                  height: (w * 0.12).clamp(44.0, 70.0),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? ColorManager.blue
                                        : ColorManager.neutral,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: selected
                                            ? ColorManager.blue
                                            : Colors.grey.shade300),
                                  ),
                                  child: Text(labels[index],
                                      style: GoogleFonts.cairo(
                                        color: selected
                                            ? Colors.white
                                            : Colors.black,
                                        fontSize: dayFont,
                                        fontWeight: FontWeight.w400,
                                      )),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ).animate().fadeIn(duration: 350.ms),

                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _saving ? null : _saveReminder,
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: ColorManager.blue),
                      child: _saving
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : Text('حفظ المنبه',
                              style: GoogleFonts.cairo(
                                  color: Colors.white, fontSize: 16)),
                    ).animate().fadeIn(duration: 300.ms),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
