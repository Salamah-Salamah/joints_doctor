// lib/src/pages/add_note_page.dart
import 'dart:ui' show TextDirection;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class AddNotePage extends StatefulWidget {
  const AddNotePage({super.key});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;

  // maximum characters allowed
  static const int _maxChars = 400;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitting) return;
    setState(() => _submitting = true);
    // simple UX delay for smooth animation
    Future.delayed(const Duration(milliseconds: 250), () {
      Navigator.pop(context, _controller.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // allow content to resize when keyboard appears
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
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
              child: Row(
                children: [
                  Expanded(
                      child: Text('ملاحظة إضافية',
                          style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: (w * 0.048).clamp(16.0, 20.0),
                              fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // instructions + text field inside a scrollable area so keyboard won't hide buttons
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: [
                  Text('اكتب ملاحظة اختيارية سيتضمنها تقرير التشخيص',
                      style: GoogleFonts.cairo(
                          fontSize: (w * 0.036).clamp(13.0, 16.0))),
                  const SizedBox(height: 12),

                  // Text field: constrained growth, max 400 chars
                  AnimatedContainer(
                    duration: 250.ms,
                    child: TextFormField(
                      controller: _controller,
                      textAlign: TextAlign.right,
                      minLines: 3,
                      maxLines: 6, // prevents growing forever
                      keyboardType: TextInputType.multiline,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(_maxChars),
                      ],
                      style: GoogleFonts.cairo(),
                      decoration: InputDecoration(
                        hintText: 'اكتب ملاحظتك هنا...',
                        hintStyle: GoogleFonts.cairo(),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.all(12),
                        counterText:
                            '${_controller.text.length}/$_maxChars', // shows counter
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Buttons area
                  Row(children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.green,
                            padding: const EdgeInsets.symmetric(vertical: 14)),
                        child: _submitting
                            ? SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : Text('حفظ و متابعة',
                                style: GoogleFonts.cairo(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, ''),
                        style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14)),
                        child: Text('تخطي', style: GoogleFonts.cairo()),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
