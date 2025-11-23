// lib/src/pages/diagnosis_flow_page.dart
import 'dart:ui' show TextDirection;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';
import 'diagnosis_result_page.dart';
import 'add_note_page.dart';

class DiagnosisFlowPage extends StatefulWidget {
  const DiagnosisFlowPage({super.key});

  @override
  State<DiagnosisFlowPage> createState() => _DiagnosisFlowPageState();
}

class _DiagnosisFlowPageState extends State<DiagnosisFlowPage> {
  // === Questions ===
  final List<String> _strongQuestions = [
    'هل أجريت فحص دم و فيه إيجابية و ارتفاع RF أو Anti CCP؟',
    'هل تشكو من ألم أو تيبس في عدة مفاصل يستمر أكثر من 30 دقيقة صباحا خاصة ويتحسن بالحركة؟',
    'هل تشكو من ألم أسفل الظهر أو الوركين خلفيا يزداد ليلا وبعد الراحة ومزمن بشكل هجمات؟',
    'هل لاحظت تورماً متكرراً في مفاصل اليدين أو القدمين أو الرسغين؟',
    'هل لاحظت احمرارا أو حرارة متكررة في مفصل واحد أو عدة مفاصل؟',
    'هل تزداد الآلام ليلاً خاصة و بعد الراحة و تتحسن بالحركة مع الوقت؟',
    'هل لديك ألم مفاصل متعدد (أكثر من 5 مفاصل) لأكثر من 6 أسابيع؟',
  ];

  final List<String> _mediumQuestions = [
    'هل تشكو حاليا أو شكيت سابقا من ألم متكرر في مفاصل اليدين أو الرسغين أو أمشاط القدمين؟',
    'هل أجريت تحليل دم و فيه ارتفاع ESR أو CRP؟',
    'هل هناك اصابة متناظرة في الطرفين يمين و يسار؟',
    'هل تدخن سجائر أو أرجيلة؟',
  ];

  final List<String> _weakQuestions = [
    'هل لديك أحد من الأقارب لديه مرض روماتيزمي أو صداف جلدي؟',
    'هل تشكو من قلاع فموي متكرر أكثر من 5 مرات في السنة؟',
    'هل تشكو من أعراض حساسية شمسية متكررة على الوجه خاصة؟',
    'هل تشكو من وهن عام و تعب و حرارة دون أي سبب واضح؟',
    'هل تلاحظ صعوبة في فتح مطربان أو أي علبة مغلقة أو تعب يدين بعد أقل جهد؟',
  ];

  late final List<String> _allQuestions;
  final Map<int, bool?> _answers = {};

  int _currentIndex = 0;
  bool _isAnswering = false;

  @override
  void initState() {
    super.initState();
    _allQuestions = [
      ..._strongQuestions,
      ..._mediumQuestions,
      ..._weakQuestions
    ];
  }

  // Called when user taps yes/no
  Future<void> _onAnswer(bool value) async {
    if (_isAnswering) return;
    setState(() => _isAnswering = true);

    _answers[_currentIndex] = value;

    // small delay for tap feedback + animation
    await Future.delayed(const Duration(milliseconds: 200));

    // if last question -> go to AddNotePage then result
    if (_currentIndex == _allQuestions.length - 1) {
      final note = await Navigator.push<String?>(
        context,
        MaterialPageRoute(builder: (_) => const AddNotePage()),
      );

      _goToResult(additionalNotes: note ?? '');
      return;
    }

    // else move to next
    setState(() {
      _currentIndex++;
      _isAnswering = false;
    });
  }

  void _goBack() {
    if (_currentIndex == 0) return;
    setState(() {
      _currentIndex--;
      _isAnswering = false;
    });
  }

  void _goToResult({required String additionalNotes}) {
    // split answers into the three maps expected by existing logic
    final sLen = _strongQuestions.length;
    final mLen = _mediumQuestions.length;
    final wLen = _weakQuestions.length;

    final Map<int, bool?> strongAnswers = {};
    final Map<int, bool?> mediumAnswers = {};
    final Map<int, bool?> weakAnswers = {};

    for (int i = 0; i < sLen; i++) strongAnswers[i] = _answers[i];
    for (int i = 0; i < mLen; i++) mediumAnswers[i] = _answers[sLen + i];
    for (int i = 0; i < wLen; i++) weakAnswers[i] = _answers[sLen + mLen + i];

    // IMPORTANT: Replace the diagnosis page with the result page so that
    // pressing the system 'back' button goes back to Home (the route before the diagnosis flow).
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DiagnosisResultPage(
          strongAnswers: strongAnswers,
          mediumAnswers: mediumAnswers,
          weakAnswers: weakAnswers,
          additionalNotes: additionalNotes,
          strongQuestionsList: _strongQuestions,
          mediumQuestionsList: _mediumQuestions,
          weakQuestionsList: _weakQuestions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final total = _allQuestions.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Column(
          children: [
            // Header (shared visual identity)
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
                      child: Text('التشخيص',
                          style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: (w * 0.056).clamp(18.0, 24.0),
                              fontWeight: FontWeight.bold))),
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

            const SizedBox(height: 12),

            // progress bar + counter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_currentIndex + 1) / total,
                      minHeight: 8,
                      backgroundColor: Colors.white.withOpacity(0.12),
                      valueColor: AlwaysStoppedAnimation(ColorManager.green),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${_currentIndex + 1}/$total',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // question card
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        children: [
                          // Title row
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text('السؤال ${_currentIndex + 1}',
                                style: GoogleFonts.cairo(
                                    color: ColorManager.blue,
                                    fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 12),

                          // Question text (top area)
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(
                                _allQuestions[_currentIndex],
                                style: GoogleFonts.cairo(
                                    fontSize: (w * 0.045).clamp(14.0, 18.0)),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Yes / No buttons beneath
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: _isAnswering
                                      ? null
                                      : () => _onAnswer(true),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: LinearGradient(colors: [
                                        ColorManager.green,
                                        ColorManager.ligthBlue
                                      ]),
                                      boxShadow: [
                                        BoxShadow(
                                            color: ColorManager.green
                                                .withOpacity(0.18),
                                            blurRadius: 8,
                                            offset: const Offset(0, 6))
                                      ],
                                    ),
                                    child: Center(
                                        child: Text('نعم',
                                            style: GoogleFonts.cairo(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold))),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GestureDetector(
                                  onTap: _isAnswering
                                      ? null
                                      : () => _onAnswer(false),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.white,
                                      border: Border.all(
                                          color: Colors.grey.shade300),
                                    ),
                                    child: Center(
                                        child: Text('لا',
                                            style: GoogleFonts.cairo(
                                                color: ColorManager.blue,
                                                fontWeight: FontWeight.w700))),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // small controls
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  onPressed: _currentIndex > 0 ? _goBack : null,
                                  icon: Icon(Icons.arrow_back,
                                      color: ColorManager.blue),
                                  label: Text('السابق',
                                      style: GoogleFonts.cairo(
                                          color: ColorManager.blue)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 400.ms).moveY(begin: 8),
                ),
              ),
            ),

            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
