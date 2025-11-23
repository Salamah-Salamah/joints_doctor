// lib/src/pages/doctor_information_page.dart
import 'dart:ui' show TextDirection;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:joints_doctor/core/resources/asset_manager.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class DoctorInformationPage extends StatelessWidget {
  const DoctorInformationPage({super.key});

  Future<void> _launchURL(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    try {
      bool launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح الرابط', style: GoogleFonts.cairo()),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء محاولة فتح الرابط',
              style: GoogleFonts.cairo()),
        ),
      );
    }
  }

  Future<void> _openWhatsApp(BuildContext context, String phone,
      {String message = ''}) async {
    final uriApp = Uri.parse(
        'whatsapp://send?phone=$phone&text=${Uri.encodeComponent(message)}');
    final uriWeb =
        Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    try {
      bool launched =
          await launchUrl(uriApp, mode: LaunchMode.externalApplication);
      if (launched) return;
      launched = await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
      if (launched) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('لا يوجد تطبيق واتساب مثبت أو تعذر فتح الرابط',
              style: GoogleFonts.cairo()),
        ),
      );
    } catch (e) {
      debugPrint('WhatsApp launch error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('حدث خطأ أثناء فتح واتساب', style: GoogleFonts.cairo())),
      );
    }
  }

  /// Launch phone dialer with the given phone number (prefilled).
  Future<void> _callPhone(BuildContext context, String phone) async {
    final telUri = Uri(scheme: 'tel', path: phone);
    try {
      if (await canLaunchUrl(telUri)) {
        await launchUrl(telUri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح تطبيق الهاتف', style: GoogleFonts.cairo()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint('Phone launch error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('حدث خطأ أثناء محاولة الاتصال', style: GoogleFonts.cairo()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Reusable small row that uses your design asset instead of icon.
  Widget _experienceRow(BuildContext context, String text,
      {String assetPath = 'assets/designs/1.png'}) {
    final w = MediaQuery.of(context).size.width;
    final imgSize = (w * 0.10).clamp(28.0, 44.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Use Image.asset with errorBuilder fallback to Icon (safe)
          SizedBox(
            width: imgSize * 1.15,
            height: imgSize * 1.15,
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(Icons.check_circle,
                  color: ColorManager.blue, size: imgSize * 0.9),
            ).animate().fadeIn(duration: 400.ms).scale(
                begin: Offset(0.95, 0.95),
                end: Offset(1.0, 1.0),
                duration: 450.ms),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(fontSize: (w * 0.038).clamp(14.0, 16.0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactRow(
      BuildContext context, IconData icon, String label, String value,
      {VoidCallback? onTap}) {
    final w = MediaQuery.of(context).size.width;
    final row = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon,
              color: ColorManager.blue, size: (w * 0.055).clamp(18.0, 22.0)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.cairo(
                      fontSize: (w * 0.034).clamp(12.0, 14.0),
                      color: Colors.grey[600])),
              const SizedBox(height: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(value,
                    style: GoogleFonts.cairo(
                        fontSize: (w * 0.04).clamp(14.0, 16.0),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: row,
      );
    } else {
      return row;
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final safeTop = MediaQuery.of(context).padding.top;
    final titleSize = (w * 0.06).clamp(18.0, 26.0);
    final subtitleSize = (w * 0.04).clamp(14.0, 18.0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Column(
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
                          Text('معلومات عن الطبيب',
                              style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('مُختصر عن الخبرات وطرق التواصل',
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

            // content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // avatar + name
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // If you have a real photo, replace CircleAvatar.child with Image.asset(...)
                              // replace previous CircleAvatar block with this:
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SizedBox(
                                  // keeps a roughly square photo responsive to screen width
                                  width: (w * 0.48).clamp(120.0, 280.0),
                                  height: (w * 0.48).clamp(120.0, 280.0),
                                  child: Image.asset(
                                    "assets/images/doctor_info_pic.png",
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      // graceful fallback if asset not found
                                      return Container(
                                        color: ColorManager.ligthBlue,
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.person,
                                          size: (w * 0.18).clamp(48.0, 96.0),
                                          color: Colors.white,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ).animate().fadeIn(duration: 400.ms).scale(
                                  begin: const Offset(0.95, 0.95),
                                  end: const Offset(1.0, 1.0),
                                  duration: 450.ms),

                              const SizedBox(height: 14),
                              Text('الدكتور مهند فريد أبوكرشة',
                                  style: GoogleFonts.cairo(
                                      fontSize: (w * 0.055).clamp(18.0, 24.0),
                                      fontWeight: FontWeight.bold,
                                      color: ColorManager.blue)),
                              const SizedBox(height: 6),
                              Text('أخصائي أمراض المفاصل والروماتيزم',
                                  style: GoogleFonts.cairo(
                                      fontSize: (w * 0.04).clamp(13.0, 16.0),
                                      color: Colors.grey[700])),
                            ]),
                      ).animate().fadeIn(),

                      const SizedBox(height: 12),

                      // specializations card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('التخصصات والخبرة',
                                    style: GoogleFonts.cairo(
                                        fontSize: (w * 0.045).clamp(14.0, 18.0),
                                        fontWeight: FontWeight.bold,
                                        color: ColorManager.blue)),
                                const SizedBox(height: 10),
                                // Use the design image for each row
                                _experienceRow(context,
                                    'علاج أمراض المفاصل و الروماتيزم والمناعة',
                                    assetPath: ImageAssetManager.d1),
                                _experienceRow(context,
                                    'علاج آلام الركبة والورك والكتف وكافة المفاصل',
                                    assetPath: ImageAssetManager.d3),
                                _experienceRow(context,
                                    'علاج روماتيزم الأطفال والحمى الرثوية',
                                    assetPath: ImageAssetManager.d13),
                                _experienceRow(context,
                                    'متخصص بحقن البلازما الغنية بالصفيحات PRP بالمفاصل والعضلات',
                                    assetPath: ImageAssetManager.d14),
                                _experienceRow(context,
                                    'علاج آلام الرقبة والظهر و هشاشة العظام والأذيات الرياضية',
                                    assetPath: ImageAssetManager.d15),
                                _experienceRow(context,
                                    'مدرس في كلية الطب جامعة حماه منذ 2015',
                                    assetPath: ImageAssetManager.d16),
                                _experienceRow(context,
                                    'حائز على شهادة البورد السوري في أمراض المفاصل',
                                    assetPath: ImageAssetManager.d17),
                                _experienceRow(context,
                                    'محاضر في مؤتمرات رابطة أمراض المفاصل ومؤتمرات الجامعة',
                                    assetPath: ImageAssetManager.d18),
                                _experienceRow(context,
                                    'إشراف على ترجمة العديد من المراجع العلمية لأمراض الروماتيزم',
                                    assetPath: ImageAssetManager.d19),
                              ]),
                        ),
                      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.02),

                      const SizedBox(height: 14),

                      // social & contact card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('للتواصل مع الطبيب (اضغط)',
                                    style: GoogleFonts.cairo(
                                        fontSize: (w * 0.045).clamp(14.0, 18.0),
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _socialButton(
                                        context,
                                        ImageAssetManager.instagram,
                                        'انستاغرام',
                                        Colors.amber[800]!,
                                        'https://www.instagram.com/muhannadabokurshah?igsh=MWNuMXNkZjB3Yzlrdg=='),
                                    _socialButton(
                                        context,
                                        ImageAssetManager.youtube,
                                        'يوتيوب',
                                        Colors.red.shade700,
                                        'https://youtube.com/@muhannad_rheumatology?si=JHrW69HETmPpBW7L'),
                                    _socialButton(
                                        context,
                                        ImageAssetManager.facebook,
                                        'فيسبوك',
                                        Colors.blue.shade800,
                                        'https://www.facebook.com/share/1GAp6kGa3X/'),
                                  ],
                                ),
                              ]),
                        ),
                      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.02),

                      const SizedBox(height: 14),

                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('معلومات التواصل',
                                    style: GoogleFonts.cairo(
                                        fontSize: (w * 0.045).clamp(14.0, 18.0),
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                // tappable phone row (opens dialer)
                                _contactRow(
                                  context,
                                  Icons.phone,
                                  'رقم الهاتف (اضغط للاتصال)',
                                  '+963 994 097 783',
                                  onTap: () =>
                                      _callPhone(context, '+963994097783'),
                                ),
                                const SizedBox(height: 6),
                                _contactRow(context, Icons.location_on,
                                    'العنوان', 'حماة - سوريا'),
                                const SizedBox(height: 8),
                                // optional quick whatsapp button
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => _openWhatsApp(
                                            context, '963994097783',
                                            message:
                                                'مرحباً دكتور، أريد استفسار...'),
                                        icon: const Icon(Icons.chat,
                                            color: Colors.white),
                                        label: Text('تواصل عبر واتساب',
                                            style: GoogleFonts.cairo(
                                                color: Colors.white)),
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: ColorManager.green,
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 12)),
                                      ),
                                    ),
                                  ],
                                ),
                              ]),
                        ),
                      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.02),

                      const SizedBox(height: 18),
                    ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialButton(BuildContext context, String assetPath, String label,
      Color labelColor, String url) {
    final w = MediaQuery.of(context).size.width;
    final imgWidth = (w * 0.20).clamp(48.0, 88.0);

    return InkWell(
      onTap: () => _launchURL(context, url),
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          SizedBox(
            width: imgWidth,
            height: imgWidth,
            child: Image.asset(assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.public,
                    size: imgWidth * 0.7, color: ColorManager.blue)),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: GoogleFonts.cairo(
                  fontSize: (w * 0.035).clamp(12.0, 14.0),
                  color: labelColor,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
