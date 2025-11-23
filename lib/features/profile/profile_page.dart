// lib/src/pages/profile_page.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:joints_doctor/core/models/user_model.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:joints_doctor/features/auth/personal_info_page.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = StorageService.getUser();
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('حدث خطأ أثناء تحميل البيانات: $e'),
              backgroundColor: Colors.red),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _editProfile() async {
    if (_user == null) return;

    final result = await Navigator.push(context,
        MaterialPageRoute(builder: (context) => const PersonalInfoPage()));
    if (result == true || result == null) {
      // reload after possible changes
      _loadUserData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final headerTitleSize = (w * 0.055).clamp(18.0, 24.0);

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        body: Column(children: [
          // header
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
            child: Row(children: [
              Expanded(
                  child: Text('الملف الشخصي',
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
            ]),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _user == null
                    ? Center(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_off,
                                  size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text('لم يتم العثور على معلومات المستخدم',
                                  style: GoogleFonts.cairo(
                                      fontSize: 16, color: Colors.grey)),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () async {
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const PersonalInfoPage()));
                                  _loadUserData();
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: ColorManager.blue),
                                child: Text('إضافة معلومات',
                                    style:
                                        GoogleFonts.cairo(color: Colors.white)),
                              ).animate().fadeIn(),
                            ]),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: CircleAvatar(
                                        radius: 40,
                                        backgroundColor: ColorManager.blue,
                                        child: const Icon(Icons.person,
                                            size: 40, color: Colors.white)),
                                  ).animate().fadeIn().scale(),
                                  const SizedBox(height: 20),
                                  _buildInfoRow('الجنس', _user!.gender),
                                  const SizedBox(height: 16),
                                  _buildInfoRow('الحالة الاجتماعية',
                                      _user!.isMarried ? 'متزوج' : 'أعزب'),
                                  if (_user!.gender == 'أنثى' &&
                                      _user!.isMarried) ...[
                                    const SizedBox(height: 16),
                                    _buildInfoRow(
                                        'عدد الأطفال',
                                        (_user!.childrenCount == null ||
                                                _user!.childrenCount == 0)
                                            ? 'لا يوجد'
                                            : '${_user!.childrenCount}'),
                                  ],
                                  const SizedBox(height: 16),
                                  // show birth YEAR only
                                  _buildInfoRow('سنة الميلاد',
                                      '${_user!.birthDate.year}'),
                                  const SizedBox(height: 16),
                                  _buildInfoRow(
                                      'العمر', '${_user!.calculatedAge} سنة'),
                                  const SizedBox(height: 16),
                                  _buildInfoRow(
                                      'الاسم',
                                      _user!.fullName.length < 20
                                          ? _user!.fullName
                                          : "${_user!.fullName.substring(0, 19)} ..."),
                                  const SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _editProfile,
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.white,
                                      ),
                                      label: Text('تعديل المعلومات',
                                          style: GoogleFonts.cairo(
                                              color: Colors.white)),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: ColorManager.blue,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12)),
                                    ).animate().fadeIn(),
                                  ),
                                ]),
                          ),
                        ),
                      ),
          ),
        ]),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ]),
    );
  }
}
