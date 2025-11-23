// lib/src/pages/personal_info_page.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:joints_doctor/core/models/user_model.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(); // full name
  final _childrenController = TextEditingController(); // numeric children input
  final _yearController = TextEditingController(); // new: birth year input

  String? _selectedGender;
  bool? _isMarried;
  int? _childrenCount;
  DateTime? _selectedBirthDate; // will be set from year input

  final List<String> _genders = ['ذكر', 'أنثى'];
  final List<String> _marriageOptions = ['نعم', 'لا'];

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _childrenController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _savePersonalInfo() async {
    if (!_formKey.currentState!.validate()) return;

    // ensure required fields
    if (_selectedGender == null ||
        (_selectedGender == 'أنثى' && _isMarried == null) ||
        _yearController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء جميع الحقول المطلوبة')),
      );
      return;
    }

    // children validation for married female
    if (_selectedGender == 'أنثى' && _isMarried == true) {
      final txt = _childrenController.text.trim();
      final parsed = int.tryParse(txt);
      if (txt.isEmpty || parsed == null || parsed < 0 || parsed > 50) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء إدخال عدد أطفال صالح (0 - 50)')),
        );
        return;
      }
      _childrenCount = parsed;
    } else {
      _childrenCount = null;
    }

    // parse year safely
    final yearTxt = _yearController.text.trim();
    final parsedYear = int.tryParse(yearTxt);
    final currentYear = DateTime.now().year;
    if (parsedYear == null || parsedYear < 1900 || parsedYear > currentYear) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال سنة ميلاد صحيحة')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // we store a DateTime for compatibility with existing code,
      // choose Jan 1st of the entered year (keeps storage shape).
      final birthDate = DateTime(parsedYear, 1, 1);
      final age = DateTime.now().year - parsedYear;

      final user = UserModel(
        gender: _selectedGender!,
        isMarried: _selectedGender == 'أنثى' ? (_isMarried ?? false) : false,
        childrenCount: _childrenCount,
        birthDate: birthDate,
        fullName: _nameController.text.trim(),
        age: age,
      );

      await StorageService.saveUser(user);

      // show success (green), then navigate replace to home
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ المعلومات',
              style: GoogleFonts.cairo(color: Colors.white)),
          backgroundColor: ColorManager.green,
          duration: const Duration(milliseconds: 900),
        ),
      );

      // small delay so user notices the snackBar
      await Future.delayed(const Duration(milliseconds: 450));

      if (mounted)
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('حدث خطأ أثناء الحفظ: $e'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // helper to clear marriage/children fields
  void _clearMarriageAndChildren() {
    _isMarried = null;
    _childrenController.clear();
    _childrenCount = null;
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final headerTitleSize = (w * 0.055).clamp(18.0, 24.0);
    final currentYear = DateTime.now().year;

    // decide whether to show back button:
    // - if there's an existing saved user -> show back (we arrived from app normally)
    // - if no saved user (coming from splash) -> hide back button
    final bool hasSavedUser = StorageService.getUser() != null;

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
                  child: Text('المعلومات الشخصية',
                      style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: headerTitleSize,
                          fontWeight: FontWeight.bold))),

              // Show back button only if there is a saved user (i.e. not first-run from splash)
              if (hasSavedUser)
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Text('يرجى إدخال معلوماتك الشخصية',
                              style: GoogleFonts.cairo(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center)
                          .animate()
                          .fadeIn(),
                      const SizedBox(height: 20),

                      // Gender
                      Text('الجنس *',
                          style: GoogleFonts.cairo(
                              fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Row(
                              children: _genders.map((gender) {
                        final selected = _selectedGender == gender;
                        return Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4.0),
                            child: ChoiceChip(
                              label: Text(gender, style: GoogleFonts.cairo()),
                              selected: selected,
                              selectedColor: ColorManager.blue,
                              onSelected: (s) {
                                setState(() {
                                  _selectedGender = s ? gender : null;
                                  if (_selectedGender == 'ذكر')
                                    _clearMarriageAndChildren();
                                });
                              },
                            ),
                          ),
                        );
                      }).toList())
                          .animate()
                          .fadeIn(),

                      const SizedBox(height: 20),

                      // Marriage (female only)
                      if (_selectedGender == 'أنثى') ...[
                        Text('هل أنت متزوجة؟ *',
                            style: GoogleFonts.cairo(
                                fontSize: 16, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Row(
                                children: _marriageOptions.map((option) {
                          final selected = _isMarried == (option == 'نعم');
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: ChoiceChip(
                                label: Text(option, style: GoogleFonts.cairo()),
                                selected: selected,
                                selectedColor: ColorManager.blue,
                                onSelected: (s) {
                                  setState(() {
                                    _isMarried = s ? (option == 'نعم') : null;
                                    if (_isMarried != true) {
                                      _childrenController.clear();
                                      _childrenCount = null;
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        }).toList())
                            .animate()
                            .fadeIn(),
                        const SizedBox(height: 20),
                      ],

                      // Children (if married female)
                      if (_selectedGender == 'أنثى' && _isMarried == true) ...[
                        Text('عدد الأطفال',
                            style: GoogleFonts.cairo(
                                fontSize: 16, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _childrenController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2)
                          ],
                          decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              hintText: 'أدخل عدد الأطفال (0 - 50)',
                              prefixIcon: const Icon(Icons.child_care)),
                          validator: (value) {
                            if (_selectedGender == 'أنثى' &&
                                _isMarried == true) {
                              final txt = value?.trim() ?? '';
                              final parsed = int.tryParse(txt);
                              if (txt.isEmpty) return 'يرجى إدخال عدد الأطفال';
                              if (parsed == null)
                                return 'الرجاء إدخال رقم صحيح';
                              if (parsed < 0 || parsed > 50)
                                return 'العدد يجب أن يكون بين 0 و 50';
                            }
                            return null;
                          },
                        ).animate().fadeIn(),
                        const SizedBox(height: 20),
                      ],

                      // Birth year (new)
                      Text('سنة الميلاد *',
                          style: GoogleFonts.cairo(
                              fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _yearController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4)
                        ],
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          hintText: 'ادخل السنة (مثال: 1990)',
                          prefixIcon: const Icon(Icons.calendar_today),
                        ),
                        validator: (value) {
                          final txt = value?.trim() ?? '';
                          if (txt.isEmpty) return 'يرجى إدخال سنة الميلاد';
                          final parsed = int.tryParse(txt);
                          final currentYear = DateTime.now().year;
                          if (parsed == null) return 'يرجى إدخال رقم صالح';
                          if (parsed < 1900 || parsed > currentYear)
                            return 'السنة يجب أن تكون بين 1900 و $currentYear';
                          return null;
                        },
                      ).animate().fadeIn(),

                      const SizedBox(height: 20),

                      // Full name
                      Text('الاسم الكامل *',
                          style: GoogleFonts.cairo(
                              fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'أدخل الاسم (الأول على الأقل)',
                            prefixIcon: Icon(Icons.person)),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty)
                            return 'يرجى إدخال الاسم';
                          if (value.trim().length < 3)
                            return 'الاسم يجب أن يكون على الأقل 3 أحرف';
                          return null;
                        },
                      ).animate().fadeIn(),

                      const SizedBox(height: 30),

                      ElevatedButton(
                        onPressed: _isLoading ? null : _savePersonalInfo,
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: ColorManager.blue),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : Text('حفظ المعلومات',
                                style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                      ).animate().fadeIn(),
                    ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
