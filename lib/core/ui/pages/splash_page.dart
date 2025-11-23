import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:joints_doctor/core/resources/asset_manager.dart';
import 'package:joints_doctor/features/auth/personal_info_page.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:joints_doctor/core/ui/pages/home_page.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> logoScale;
  late Animation<double> textScale;

  bool showLogo = false;
  bool showText = false;

  @override
  void initState() {
    super.initState();

    // 5-second master animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    // Logo scales slightly
    logoScale = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Text small scale animation
    textScale = Tween<double>(begin: 0.85, end: 0.9).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 1.0, curve: Curves.linear),
      ),
    );

    // show pieces
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => showLogo = true);
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => showText = true);
    });

    _controller.forward();

    // Navigate after animation ends (5 seconds)
    Future.delayed(const Duration(seconds: 5), () => _navigate());
  }

  Future<void> _navigate() async {
    // IMPORTANT:
    // don't call StorageService.isFirstLaunch() here because that method
    // flips the stored "first launch" flag when called. Instead check actual
    // user data presence: as long as user data is null -> go to PersonalInfoPage.
    //
    // Make sure StorageService.init() was called in main() before runApp.

    // get stored user (synchronous in your StorageService)
    final user = StorageService.getUser();

    Widget next;
    if (user == null) {
      // no saved user -> force entering personal info
      next = const PersonalInfoPage();
    } else {
      next = const HomePage();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ---------------- LOGO ----------------
            AnimatedOpacity(
              opacity: showLogo ? 1 : 0,
              duration: const Duration(milliseconds: 1500),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) {
                  return Transform.scale(
                    scale: logoScale.value,
                    child: Image.asset(
                      ImageAssetManager.logo,
                      width: w * 0.65,
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: h * 0.01),

            // ---------------- TEXT ----------------
            AnimatedOpacity(
              opacity: showText ? 1 : 0,
              duration: const Duration(milliseconds: 1500),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) {
                  return Transform.scale(
                    scale: textScale.value,
                    child: Text(
                      'الدكتور مهند فريد أبوكرشة',
                      style: GoogleFonts.cairo(
                        fontSize: w * 0.055,
                        fontWeight: FontWeight.bold,
                        color: ColorManager.blue,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
