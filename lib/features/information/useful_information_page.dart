import 'dart:ui' show TextDirection;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class UsefulInformationPage extends StatefulWidget {
  const UsefulInformationPage({super.key});

  @override
  State<UsefulInformationPage> createState() => _UsefulInformationPageState();
}

class _UsefulInformationPageState extends State<UsefulInformationPage> {
  final Map<String, bool> _expandedItems = {};

  final List<Map<String, String>> _prpInformation = [
    {
      'question': 'ما هو الـ PRP؟',
      'answer':
          '''PRP هو اختصار لـ Platelet-Rich Plasma، وهي بلازما غنية بالصفيحات تُستخرج من دم المريض نفسه. تحتوي هذه الصفيحات على عوامل نمو طبيعية تساعد على تحفيز شفاء الأنسجة وتخفيف الالتهاب.

كيف تعمل إبرة البلازما الغنية بالصفيحات؟
تعمل الصفيحات الدموية على إطلاق عوامل النمو والتي تساعد في:
• تسريع عملية الشفاء
• تقليل الالتهاب
• تحفيز إنتاج خلايا جديدة''',
    },
    {
      'question': 'الفوائد الطبية المؤكدة',
      'answer': '''✅ الفوائد الطبية المؤكدة:

✔️ يخفف الألم ويحسن وظيفة المفصل
✔️ يحفّز ترميم الغضروف والأنسجة المتضررة
✔️ يقلل الالتهاب بشكل طبيعي
✔️ يبطئ تطور خشونة المفصل
✔️ آمن لأنه مستخرج من دم المريض نفسه
✔️ يُجرى داخل العيادة بدون حاجة لتخدير أو إقامة بالمشفى''',
    },
    {
      'question': 'لمن يُنصح باستخدام الـ PRP؟',
      'answer': '''🧬 لمن يُنصح باستخدام الـ PRP؟

🔹 مرضى خشونة المفاصل في مراحلها الأولى والمتوسطة
🔹 الرياضيون أو المصابون بإجهاد الأوتار (مثل أوتار الكتف أو مرفق التنس )
🔹 من لم يستفيدوا من العلاج الدوائي أو الطبيعي
🔹 من يرغبون في تجنب العمليات الجراحية''',
    },
    {
      'question': 'هل العلاج مؤلم؟',
      'answer': '''ℹ️ هل العلاج مؤلم؟

الحقن يتم باستخدام إبرة دقيقة، ويشعر المريض بوخزة بسيطة فقط. يمكن العودة للمنزل مباشرة بعد الإجراء.

مدة الإجراء: 15 دقيقة فقط 
عدد الجلسات: عادة 3-5 جلسات حسب الحالة
المسافة بين الجلسات: 1-2 أسبوع''',
    },
  ];

  final List<Map<String, String>> _hyaluronicInformation = [
    {
      'question': 'ما هو الهيالورونيك أسيد؟',
      'answer': '''ماذا تعرف عن حقن الهيالورونيك أسيد؟
(المرمم الغضروفي الطبيعي)

إذا كنت تعاني من خشونة المفصل أو نقص في "ليونة" الحركة، فقد تكون حقن الهيالورونيك أسيد هي الحل الأمثل لك!

الهيالورونيك أسيد هو مادة طبيعية توجد في سائل المفاصل وتعمل ك:
• مزلق طبيعي للمفصل
• ممتص للصدمات
• مغذي للغضروف''',
    },
    {
      'question': 'كيف تعمل حقن الهيالورونيك أسيد؟',
      'answer': '''🔍 كيف تعمل حقن الهيالورونيك أسيد؟

1. استعادة التزليق الطبيعي للمفصل
2. تقليل الاحتكاك بين سطوح المفصل
3. تحسين مرونة ونطاق حركة المفصل
4. تقليل الألم والالتهاب
5. تحفيز إنتاج الغضروف الطبيعي''',
    },
    {
      'question': 'الفوائد العلاجية',
      'answer': '''✅ الفوائد العلاجية:

✔️ تخفيف الألم المزمن في المفاصل
✔️ تحسين مرونة ونطاق الحركة
✔️ تأثير طويل الأمد (6-12 شهر)
✔️ علاج آمن وطبيعي
✔️ بديل فعال للجراحة في الحالات المتقدمة
✔️ يُجرى في العيادة بدون ألم أو حاجة للتخدير''',
    },
    {
      'question': 'لمن تُنصح حقن الهيالورونيك أسيد؟',
      'answer': '''🎯 لمن تُنصح حقن الهيالورونيك أسيد؟

🔸 مرضى خشونة المفاصل (التهاب المفاصل التنكسي)
🔸 من يعانون من آلام مزمنة في الركبة أو الورك
🔸 من لم يستجيبوا للعلاجات التحفظية الأخرى
🔸 الرياضيون المصابون بإجهاد المفاصل
🔸 من يرغبون في تأخير أو تجنب الجراحة''',
    },
    {
      'question': 'معلومات إضافية مهمة',
      'answer': '''⚠️ معلومات إضافية مهمة:

• مدة الجلسة: 15-30 دقيقة
• عدد الحقن: عادة حقنة واحدة أو سلسلة من 3-5 حقن
• النتائج: تبدأ بالظهور خلال 2-4 أسابيع
• مدة التأثير: 6-12 شهر حسب الحالة
• الآثار الجانبية: نادرة وخفيفة (احمرار أو تورم بسيط في موقع الحقن)

💡 نصيحة: للحصول على أفضل النتائج، يُنصح بمتابعة برنامج التأهيل الطبيعي بعد الحقن''',
    },
  ];

  final List<Map<String, String>> _botoxInfo = [
    {
      'question': 'ما هو البوتوكس؟ ',
      'answer':
          '''هو مادة طبيعية تُستخلص من نوع معين من البكتيريا، تعمل على إرخاء العضلات المشدودة أو المتشنجة، وتستخدم بجرعات مدروسة لعلاج حالات عديدة في المفاصل والجهاز العضلي.

''',
    },
    {
      'question': 'الفوائد العلاجية لحقن البوتوكس',
      'answer': '''✅ الفوائد الطبية المؤكدة:

✔️ يقلل من التقلصات العضلية المؤلمة
✔️ يحصر النهايات العصبية الناقلة لحس الألم
✔️ يحسن مدى الحركة وجودة الحياة
✔️ يقلل الاعتماد على المسكنات
✔️ مفيد خصوصًا في الحالات المزمنة التي لا تستجيب للعلاج التقليدي''',
    },
    {
      'question': 'متى يُستخدم طبيًا؟',
      'answer': '''🧬 يستخدم البوتوكس طبياً في الحالات التالية:

🔹 في حالات التشنج العضلي المزمن المرتبط بالألم المفصلي
🔹 في تيبّس أو تشنج العضلات حول مفصل الركبة أو الورك أو الكتف
🔹 في بعض حالات الألم العضلي الليفي (fibromyalgia)
🔹 حالات تنكس غضروف الركبة أو الورك الشديدة''',
    },
    {
      'question': 'كيف يتم الحقن؟',
      'answer': '''ℹ️ كيف يتم حقن البوتوكس؟ 

يُحقن البوتوكس مباشرة في العضلات أو الأنسجة المحيطة بالمفصل

يتم الإجراء في العيادة، خلال دقائق، دون حاجة لتخدير عام
يبدأ تأثيره خلال أيام ويستمر لعدة أشهر''',
    },
    {
      'question': 'معلومات اضافية قد تهمك',
      'answer': '''⚠️ معلومات إضافية مهمة  

آمن عند استخدامه بيد طبيب مختص
لا يسبب ارتخاء دائم أو ضعف عام
يُستخدم بجرعات دقيقة ومحسوبة
يُمكن تكراره كل 3–6 أشهر حسب الحاجة''',
    },
  ];

  final List<Map<String, String>> _generalInfo = [
    {
      'question': 'ما هي أمراض المناعة ؟ ',
      'answer':
          '''هي أمراض حيث تهاجم مناعة الشخص نفسه للأعضاء المختلفة بالجسم ، كالمفاصل والرئة والقلب والعين والكلية ، وتعتبر من الأمراض المزمنة والتي تتطلب علاج طويل الأمد ومتابعة لصيقة .''',
    },
    {
      'question': 'ما هو التيبس الصباحي ؟ ',
      'answer':
          '''هو شعور بالقساوة والتصلب في المفاصل ، يحدث بعد الراحة كالنوم ظهرا أو عند الاستيقاظ صباحا ، ويحدث خاصة باليدين والقدمين وأسفل الظهر''',
    },
    {
      'question': 'ما هي المفاصل الصغيرة ؟ ',
      'answer': ''' المفاصل بين سلاميات وأمشاط اليدين والقدمين بالإضافة للرسغين 

''',
    },
    {
      'question': 'ما هو حقن البلازما الغنية بالصفيحات في المفصل ؟ ',
      'answer':
          '''هو إجراء طبي يتضمن سحب كمية من الدم من المريض وفصل البلازما الغنية بالصفيحات ، ثم الحقن ضمن المفاصل و الأوتار والعضلات . تعمل إبرة البلازما عن طريق اطلاق عوامل النمو والتي تحفز تكوين خلايا جديدة وعلاج الالتهاب .''',
    },
    {
      'question': 'ماهي علامات الالتهاب في المفصل ؟ ',
      'answer': '''الألم و التورم والاحمرار والحرارة الموضعية و التيبس''',
    },
  ];

  void _toggleExpansion(String key) {
    setState(() {
      _expandedItems[key] = !(_expandedItems[key] ?? false);
    });
  }

  Widget _sectionHeader(String title, BuildContext context,
      {String? assetName}) {
    final w = MediaQuery.of(context).size.width;
    final titleSize = (w * 0.05).clamp(16.0, 20.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorManager.ligthBlue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          if (assetName != null)
            Image.asset(assetName, width: 36, height: 36, fit: BoxFit.contain)
                .animate()
                .fadeIn(),
          if (assetName != null) const SizedBox(width: 10),
          Flexible(
            child: Text(title,
                style: GoogleFonts.cairo(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue)),
          ),
        ],
      ),
    );
  }

  Widget _expandingCard(
      String uniqueKey, String question, String answer, BuildContext context) {
    final isExpanded = _expandedItems[uniqueKey] ?? false;
    final w = MediaQuery.of(context).size.width;
    final questionSize = (w * 0.045).clamp(14.0, 18.0);
    final bodySize = (w * 0.038).clamp(13.0, 16.0);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            title: Text(question,
                style: GoogleFonts.cairo(
                    fontSize: questionSize, fontWeight: FontWeight.w700)),
            trailing: AnimatedRotation(
              duration: const Duration(milliseconds: 900),
              turns: isExpanded ? 0.5 : 0.0,
              child: Icon(Icons.expand_more, color: ColorManager.blue),
            ),
            onTap: () => _toggleExpansion(uniqueKey),
          ),
          // animated expand area
          AnimatedCrossFade(
            firstChild: SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: ColorManager.neutral.withOpacity(0.6),
                borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12)),
              ),
              child: Text(answer,
                  style: GoogleFonts.cairo(fontSize: bodySize, height: 1.6)),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: isExpanded
                ? Duration(milliseconds: 600)
                : Duration(milliseconds: 400),
            secondCurve: Curves.easeOut,
            firstCurve: Curves.easeIn,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 900.ms); // subtle entrance
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final headerTitleSize = (w * 0.06).clamp(18.0, 26.0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // Header matches app identity: gradient + decorative asset
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                  top: safeTop + 14, bottom: 18, left: 16, right: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [ColorManager.blue, ColorManager.ligthBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                boxShadow: [
                  BoxShadow(
                      color: ColorManager.blue.withOpacity(0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 6))
                ],
                borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('معلومات قد تهمك',
                              style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: headerTitleSize,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('معلومات طبية مبسطة حول الإجراءات الشائعة',
                              style: GoogleFonts.cairo(
                                  color: Colors.white70,
                                  fontSize: (w * 0.035).clamp(12.0, 16.0))),
                        ]),
                  ),
                  // decorative design image if exists (use assets/designs/1.png ..)
                  Material(
                    color: Colors.white.withOpacity(0.12),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: Navigator.of(context).pop,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.arrow_forward,
                            color: Colors.white, size: w * 0.06),
                      ),
                    ),
                  ).animate().scale().fadeIn(),
                ],
              ),
            ),

            // content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PRP section
                    _sectionHeader(
                        '💉 البلازما الغنية بالصفيحات (PRP)', context,
                        assetName: _assetExists('assets/designs/2.png')
                            ? 'assets/designs/2.png'
                            : null),
                    const SizedBox(height: 12),
                    ..._prpInformation.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return _expandingCard('prp_${idx}', item['question']!,
                          item['answer']!, context);
                    }),

                    const SizedBox(height: 20),

                    // Hyaluronic
                    _sectionHeader(
                        '🧬 الهيالورونيك أسيد (المرمم الغضروفي)', context,
                        assetName: _assetExists('assets/designs/3.png')
                            ? 'assets/designs/3.png'
                            : null),
                    const SizedBox(height: 12),
                    ..._hyaluronicInformation.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return _expandingCard('hya_${idx}', item['question']!,
                          item['answer']!, context);
                    }),

                    const SizedBox(height: 20),

                    // Botox
                    _sectionHeader('البوتوكس (Botulinum Toxin)', context,
                        assetName: _assetExists('assets/designs/4.png')
                            ? 'assets/designs/4.png'
                            : null),
                    const SizedBox(height: 12),
                    ..._botoxInfo.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return _expandingCard('botox_${idx}', item['question']!,
                          item['answer']!, context);
                    }),

                    const SizedBox(height: 20),

                    // General
                    _sectionHeader('معلومات عامة قد تهمك', context,
                        assetName: _assetExists('assets/designs/4.png')
                            ? 'assets/designs/1.png'
                            : null),
                    const SizedBox(height: 12),
                    ..._generalInfo.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return _expandingCard('gen_${idx}', item['question']!,
                          item['answer']!, context);
                    }),

                    const SizedBox(height: 24),

                    // important notice card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Icon(Icons.info_outline,
                                color: ColorManager.blue, size: 36),
                            const SizedBox(height: 8),
                            Text(
                                '⚠️ هذه المعلومات للأغراض التوعوية فقط ولا تغني عن استشارة الطبيب',
                                style: GoogleFonts.cairo(
                                    fontSize: (w * 0.042).clamp(14.0, 16.0),
                                    fontWeight: FontWeight.bold,
                                    color: ColorManager.blue),
                                textAlign: TextAlign.center),
                            const SizedBox(height: 6),
                            Text(
                                'في حال وجود أي أعراض أو استفسارات، يُنصح بمراجعة الطبيب المختص',
                                style: GoogleFonts.cairo(
                                    fontSize: (w * 0.036).clamp(12.0, 14.0),
                                    color: Colors.grey[700]),
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // helper: quick check for assets — avoids runtime crash if file missing
  bool _assetExists(String path) {
    // Best-effort: AssetImage will fail at runtime if missing, but we try to be defensive.
    // You can remove this check if you guarantee assets exist.
    // In Flutter there is no synchronous API to check assets; keep simple boolean here.
    // Use this method to toggle usage of your assets (if you added them under assets/designs).
    // If you always added assets, you can replace body with `return true;`.
    return true; // assume assets exist; change to false if you didn't add them
  }
}
