// lib/src/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:joints_doctor/features/diagnosis/diagnosis_flow_page.dart';
import 'package:joints_doctor/features/notes/notes_page.dart';
import 'package:joints_doctor/features/profile/profile_page.dart';
import 'package:joints_doctor/features/reminders/reminders_page.dart';
import 'package:joints_doctor/features/doctor/doctor_information_page.dart';
import 'package:joints_doctor/features/information/useful_information_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? userName;
  bool isLoading = true;

  // animation config
  final int buttonsAppearDelayMs = 800;
  final int tileStaggerMs = 80;

  // UI state
  bool showContent = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // start entrance animation
    Future.microtask(() => setState(() => showContent = true));
  }

  Future<void> _loadUserData() async {
    try {
      final user = StorageService.getUser();
      setState(() {
        userName = user?.fullName ?? 'مستخدم';
        isLoading = false;
      });
    } catch (_) {
      setState(() {
        userName = 'مستخدم';
        isLoading = false;
      });
    }
  }

  // uniform animated push used across app
  void _push(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: page,
        ),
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
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
              child: CircularProgressIndicator(color: ColorManager.blue)),
        ),
      );
    }

    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;

    // header responsive sizes similar to DoctorInformationPage
    final titleSize = (w * 0.05).clamp(18.0, 26.0);
    final subtitleSize = (w * 0.04).clamp(13.0, 18.0);
    final headerHeight = (w * 0.18).clamp(96.0, 140.0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // subtle background gradient
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      ColorManager.ligthBlue.withOpacity(0.06),
                      Colors.white
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // small decorative blobs
            Positioned(
              top: -40,
              left: -30,
              child: _DecorBlob(size: 160, colors: [
                ColorManager.blue.withOpacity(0.12),
                ColorManager.ligthBlue.withOpacity(0.08)
              ]),
            ),
            Positioned(
              top: headerHeight - 40,
              right: -30,
              child: _DecorBlob(size: 120, colors: [
                ColorManager.green.withOpacity(0.10),
                ColorManager.ligthBlue.withOpacity(0.06)
              ]),
            ),

            // main column
            Column(
              children: [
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
                              Text('مرحباً',
                                  style: GoogleFonts.cairo(
                                      color: Colors.white70,
                                      fontSize: subtitleSize)),
                              const SizedBox(height: 6),
                              Text(
                                  userName!.length < 20
                                      ? userName!
                                      : "${userName!.substring(0, 19)} ..." ??
                                          'مستخدم',
                                  style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontSize: titleSize,
                                      fontWeight: FontWeight.bold)),
                            ]),
                      ),
                      // profile button (visually right in RTL but kept same style)
                      Material(
                        color: Colors.white.withOpacity(0.12),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _push(const ProfilePage()),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: Icon(Icons.person,
                                color: Colors.white, size: w * 0.06),
                          ),
                        ),
                      ).animate().fadeIn().scale(),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // page title
                AnimatedOpacity(
                  opacity: showContent ? 1 : 0,
                  duration: const Duration(milliseconds: 420),
                  child: Text('اختر الخدمة',
                      style: GoogleFonts.cairo(
                          fontSize: w * 0.048,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue)),
                ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.02),

                const SizedBox(height: 16),

                // stacked tiles area
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        const SizedBox(height: 4),

                        // 1) التشخيص
                        _StackedTile(
                          label: 'التشخيص',
                          subtitle: 'ابدأ بتشخيص حالتك',
                          icon: Icons.medical_services,
                          color: ColorManager.blue,
                          onTap: () => _push(const DiagnosisFlowPage()),
                          appearDelay: buttonsAppearDelayMs + tileStaggerMs * 0,
                        ),
                        const SizedBox(height: 12),

                        // 2) معلومات مفيدة
                        _StackedTile(
                          label: 'معلومات مفيدة',
                          subtitle: 'مقالات ومعلومات طبية',
                          icon: Icons.info_outline,
                          color: ColorManager.ligthBlue,
                          onTap: () => _push(const UsefulInformationPage()),
                          appearDelay: buttonsAppearDelayMs + tileStaggerMs * 1,
                        ),
                        const SizedBox(height: 12),

                        // 3) معلومات عن الطبيب
                        _StackedTile(
                          label: 'معلومات عن الطبيب',
                          subtitle: 'تعرف على الدكتور مهند',
                          icon: Icons.person,
                          color: ColorManager.green,
                          onTap: () => _push(const DoctorInformationPage()),
                          appearDelay: buttonsAppearDelayMs + tileStaggerMs * 2,
                        ),
                        const SizedBox(height: 12),

                        // 4) تنبيهات الدواء
                        _StackedTile(
                          label: 'تنبيهات الدواء',
                          subtitle: 'إدارة مواعيد الأدوية',
                          icon: Icons.notifications_active,
                          color: ColorManager.ligthBlue,
                          onTap: () => _push(const RemindersPage()),
                          appearDelay: buttonsAppearDelayMs + tileStaggerMs * 3,
                        ),
                        const SizedBox(height: 12),

                        // 5) الملاحظات
                        _StackedTile(
                          label: 'الملاحظات',
                          subtitle: 'سجل ملاحظاتك الطبية',
                          icon: Icons.note_alt,
                          color: ColorManager.blue,
                          onTap: () => _push(const NotesPage()),
                          appearDelay: buttonsAppearDelayMs + tileStaggerMs * 4,
                        ),
                        const SizedBox(height: 36),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Big stacked rounded tile (like your screenshot)
class _StackedTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final int appearDelay;
  const _StackedTile({
    Key? key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.appearDelay,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final tileHeight = (w * 0.22).clamp(72.0, 96.0);

    return Animate(
      effects: [
        FadeEffect(
            delay: Duration(milliseconds: appearDelay), duration: 450.ms),
        MoveEffect(
            begin: const Offset(0, 8),
            delay: Duration(milliseconds: appearDelay),
            duration: 420.ms),
      ],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: tileHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.95), color.withOpacity(0.82)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: color.withOpacity(0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 8))
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                // left chevron
                Icon(Icons.arrow_back,
                    color: Colors.white.withOpacity(0.95),
                    size: tileHeight * 0.22),
                const SizedBox(width: 10),

                // text column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(label,
                          style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: w * 0.046,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(subtitle,
                          style: GoogleFonts.cairo(
                              color: Colors.white.withOpacity(0.95),
                              fontSize: w * 0.034)),
                    ],
                  ),
                ),

                // right icon circle
                Container(
                  width: tileHeight * 0.48,
                  height: tileHeight * 0.48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      Icon(icon, color: Colors.white, size: tileHeight * 0.28),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple decorative soft blob widget
class _DecorBlob extends StatelessWidget {
  final double size;
  final List<Color> colors;
  const _DecorBlob({Key? key, required this.size, required this.colors})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: RadialGradient(
              colors: colors, radius: 0.8, center: Alignment.center),
          borderRadius: BorderRadius.circular(size * 0.5),
          boxShadow: [
            BoxShadow(color: colors.first.withOpacity(0.06), blurRadius: 18)
          ],
        ),
      ),
    );
  }
}
