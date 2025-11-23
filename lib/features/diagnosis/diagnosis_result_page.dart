// lib/src/pages/diagnosis_result_page.dart
import 'dart:ui' show TextDirection;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:joints_doctor/core/models/user_model.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class DiagnosisResultPage extends StatefulWidget {
  final Map<int, bool?> strongAnswers;
  final Map<int, bool?> mediumAnswers;
  final Map<int, bool?> weakAnswers;
  final String additionalNotes;

  final List<String> strongQuestionsList;
  final List<String> mediumQuestionsList;
  final List<String> weakQuestionsList;

  const DiagnosisResultPage({
    super.key,
    required this.strongAnswers,
    required this.mediumAnswers,
    required this.weakAnswers,
    required this.additionalNotes,
    required this.strongQuestionsList,
    required this.mediumQuestionsList,
    required this.weakQuestionsList,
  });

  @override
  State<DiagnosisResultPage> createState() => _DiagnosisResultPageState();
}

class _DiagnosisResultPageState extends State<DiagnosisResultPage> {
  String _diagnosisResult = '';
  bool _hasStrongPositive = false;
  bool _hasMediumPositive = false;
  bool _hasWeakPositive = false;

  UserModel? _user;
  bool _isLoading = true;

  // summary expand state
  bool _showSummary = false;

  @override
  void initState() {
    super.initState();
    _calculateDiagnosis();
    _loadUserData();
  }

  void _calculateDiagnosis() {
    _hasStrongPositive = widget.strongAnswers.values.any((a) => a == true);
    _hasMediumPositive = widget.mediumAnswers.values.any((a) => a == true);
    _hasWeakPositive = widget.weakAnswers.values.any((a) => a == true);

    if (_hasStrongPositive) {
      _diagnosisResult = '''
من الواضح أنك تعاني من أعراض التهابية تشير لأحد أنواع التهاب المفاصل الروماتيزمي.

يجب مراجعة طبيب أمراض المفاصل والروماتيزم بأقرب وقت منعا لامتداد الإصابة لمفاصل جديدة ومنعا لحدوث تخرب وتشوه في المفاصل
''';
    } else if (_hasMediumPositive) {
      _diagnosisResult = '''
الأعراض لديك قد توجه بشكل بسيط لأحد أمراض المفاصل والروماتيزم، أقترح عليك المراقبة بشكل جيد والإنتباه للأعراض المفصلية التي قد تحدث في المستقبل.

في حال استمرار الشكاية لفترة طويلة أو تطور أعراض جديدة يفضل مراجعة طبيب مفاصل وروماتيزم لطلب فحوص اضافية
''';
    } else if (_hasWeakPositive) {
      _diagnosisResult = '''
من المستبعد وجود التهاب مفاصل مزمن، راقب الوضع وأعد الاختبار لاحقا في حال تطور أي أعراض اضافية
''';
    } else {
      _diagnosisResult = '''
لا توجد مؤشرات قوية لالتهاب المفاصل في الوقت الحالي، راقب حالتك الصحية وأعد الاختبار في حال ظهور أعراض جديدة
''';
    }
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
            SnackBar(content: Text('حدث خطأ أثناء تحميل البيانات: $e')));
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendToWhatsApp() async {
    try {
      final userName = _user?.fullName ?? 'غير محدد';
      final userAge = _user!.calculatedAge;
      final userGender = _user?.gender ?? 'غير محدد';
      final userIsMarried = _user?.isMarried ?? false;
      final numberOfChildren = _user?.childrenCount ?? 0;

      String buildSectionText(List<String> questions, Map<int, bool?> answers) {
        return questions.asMap().entries.map((entry) {
          final q = entry.value;
          final a = (answers[entry.key] == true) ? 'نعم' : 'لا';
          return '$q: $a';
        }).join('\n');
      }

      final strongText =
          buildSectionText(widget.strongQuestionsList, widget.strongAnswers);
      final mediumText =
          buildSectionText(widget.mediumQuestionsList, widget.mediumAnswers);
      final weakText =
          buildSectionText(widget.weakQuestionsList, widget.weakAnswers);

      final message = '''
📋 *تقرير التشخيص الطبي*

👤 *معلومات المريض:*
الاسم: $userName
العمر: $userAge سنة
الجنس: $userGender
الحالة الاجتماعية: ${userIsMarried ? 'متزوج' : 'أعزب'}
عدد الأطفال: $numberOfChildren

🔍 *نتائج التشخيص:*
$_diagnosisResult

📊 *الإجابات على الأسئلة:*


$strongText

$mediumText

$weakText

📝 *ملاحظات إضافية:*
${widget.additionalNotes.isNotEmpty ? widget.additionalNotes : 'لا توجد ملاحظات'}

---
تم إرسال هذا التقرير من تطبيق دكتور مهند فريد أبوكرشة
''';

      final phoneNumber = '+963994097783';
      final encodedMessage = Uri.encodeComponent(message);
      final whatsappUrl =
          Uri.parse('https://wa.me/$phoneNumber?text=$encodedMessage');

      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        throw 'لا يمكن فتح تطبيق واتساب';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
      }
    }
  }

  Widget _qRow(String q, bool? a, BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final color = (a == true) ? ColorManager.green : Colors.grey.shade600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Text(q,
                  style: GoogleFonts.cairo(
                      fontSize: (w * 0.038).clamp(13.0, 16.0)))),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.22)),
            ),
            child: Text(a == true ? 'نعم' : 'لا',
                style: GoogleFonts.cairo(
                    color: color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContent(BuildContext context) {
    // combine all questions in order (strong, medium, weak)
    final List<Widget> rows = [];

    rows.addAll(widget.strongQuestionsList
        .asMap()
        .entries
        .map((e) => _qRow(e.value, widget.strongAnswers[e.key], context)));
    rows.add(const SizedBox(height: 8));
    rows.addAll(widget.mediumQuestionsList
        .asMap()
        .entries
        .map((e) => _qRow(e.value, widget.mediumAnswers[e.key], context)));
    rows.add(const SizedBox(height: 8));
    rows.addAll(widget.weakQuestionsList
        .asMap()
        .entries
        .map((e) => _qRow(e.value, widget.weakAnswers[e.key], context)));

    if (widget.additionalNotes.isNotEmpty) {
      rows.add(const SizedBox(height: 12));
      rows.add(Text('ملاحظات إضافية',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold)));
      rows.add(const SizedBox(height: 8));
      rows.add(Text(widget.additionalNotes, style: GoogleFonts.cairo()));
    }

    return Column(children: rows);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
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
                        ]),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text('نتيجة التشخيص',
                                style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontSize: (w * 0.056).clamp(18.0, 24.0),
                                    fontWeight: FontWeight.bold))),
                        Material(
                          color: Colors.white.withOpacity(0.12),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pushNamed(context, '/home'),
                            child: Container(
                                padding: const EdgeInsets.all(10),
                                child: Icon(Icons.arrow_forward,
                                    color: Colors.white, size: w * 0.06)),
                          ),
                        ).animate().fadeIn().scale(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Card(
                              elevation: 4,
                              color: _hasStrongPositive
                                  ? Colors.red.shade50
                                  : _hasMediumPositive
                                      ? Colors.orange.shade50
                                      : Colors.green.shade50,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Icon(
                                            _hasStrongPositive
                                                ? Icons.warning
                                                : _hasMediumPositive
                                                    ? Icons.info
                                                    : Icons.check_circle,
                                            color: _hasStrongPositive
                                                ? Colors.red
                                                : _hasMediumPositive
                                                    ? Colors.orange
                                                    : Colors.green,
                                            size: 30),
                                        const SizedBox(width: 8),
                                        Text('نتيجة التشخيص',
                                            style: GoogleFonts.cairo(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: _hasStrongPositive
                                                    ? Colors.red
                                                    : _hasMediumPositive
                                                        ? Colors.orange
                                                        : Colors.green)),
                                      ]),
                                      const SizedBox(height: 12),
                                      Text(_diagnosisResult,
                                          style: GoogleFonts.cairo(
                                              fontSize:
                                                  (w * 0.04).clamp(14.0, 16.0),
                                              height: 1.5)),
                                    ]),
                              ),
                            ).animate().fadeIn(duration: 500.ms).scale(),

                            const SizedBox(height: 16),

                            // Collapsible summary card (like useful_information_page style)
                            Card(
                              elevation: 2,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                children: [
                                  ListTile(
                                    title: Text('ملخص الإجابات (اضغط للعرض)',
                                        style: GoogleFonts.cairo(
                                            fontWeight: FontWeight.bold)),
                                    trailing: AnimatedRotation(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      turns: _showSummary ? 0.5 : 0.0,
                                      child: Icon(Icons.expand_more,
                                          color: ColorManager.blue),
                                    ),
                                    onTap: () => setState(
                                        () => _showSummary = !_showSummary),
                                  ),
                                  AnimatedCrossFade(
                                    firstChild: const SizedBox.shrink(),
                                    secondChild: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 10),
                                      child: _buildSummaryContent(context),
                                    ),
                                    crossFadeState: _showSummary
                                        ? CrossFadeState.showSecond
                                        : CrossFadeState.showFirst,
                                    duration: const Duration(milliseconds: 400),
                                    firstCurve: Curves.easeIn,
                                    secondCurve: Curves.easeOut,
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(duration: 300.ms),

                            const SizedBox(height: 20),

                            // centered buttons
                            Center(
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                alignment: WrapAlignment.center,
                                children: [
                                  SizedBox(
                                    width: (w * 0.86).clamp(260.0, 520.0),
                                    child: ElevatedButton.icon(
                                      onPressed: _sendToWhatsApp,
                                      icon: const Icon(Icons.chat),
                                      label: Text(
                                          'إرسال النتائج للطبيب عبر واتساب',
                                          style: GoogleFonts.cairo(
                                              color: Colors.white)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: ColorManager.green,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: (w * 0.86).clamp(260.0, 520.0),
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          Navigator.pushNamed(context, '/home'),
                                      style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14)),
                                      child: Text('العودة إلى الصفحة الرئيسية',
                                          style: GoogleFonts.cairo()),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                          ]),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
