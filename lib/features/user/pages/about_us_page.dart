import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/config/app_constants.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';

class AboutUsPage extends StatefulWidget {
  const AboutUsPage({super.key});

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset > 5 && !_isScrolled) {
      setState(() => _isScrolled = true);
    } else if (_scrollController.offset <= 5 && _isScrolled) {
      setState(() => _isScrolled = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bool isZh = Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';

    const Color primaryPurple = AppTheme.primaryPurple;
    const Color titleBgColor = Color(0xFFE8E2F0);
    const Color pageBgColor = Color(0xFFFEF7FF);

    return Scaffold(
      backgroundColor: pageBgColor,
      appBar: AppBar(
        backgroundColor: _isScrolled ? titleBgColor : pageBgColor,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: Text(
          s.aboutUs,
          style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildParagraph(s.aboutUsIntro, indent: isZh),
            _buildSectionTitle(s.aboutUsMissionTitle),
            _buildParagraph(s.aboutUsMissionDesc, indent: isZh),
            _buildSectionTitle(s.aboutUsWhyTitle),
            _buildBulletPoint(s.aboutUsFeature1Title, s.aboutUsFeature1Desc, isZh: isZh),
            _buildBulletPoint(s.aboutUsFeature2Title, s.aboutUsFeature2Desc, isZh: isZh),
            _buildBulletPoint(s.aboutUsFeature3Title, s.aboutUsFeature3Desc, isZh: isZh),
            _buildSectionTitle(s.aboutUsFutureTitle),
            _buildParagraph(s.aboutUsFutureDesc, indent: isZh),
            const SizedBox(height: 10),
            _buildParagraph(s.aboutUsContact1, indent: isZh),
            _buildParagraph(s.aboutUsContact2, indent: isZh),
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryPurple.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.email_outlined, size: 18, color: primaryPurple),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SelectableText.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
                            children: [
                              TextSpan(
                                text: s.aboutUsEmailLabel,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const TextSpan(text: AppConstants.officialEmail),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.language_outlined, size: 18, color: primaryPurple),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SelectableText.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
                            children: [
                              TextSpan(
                                text: s.aboutUsWebsiteLabel,
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const TextSpan(text: AppConstants.officialWebsite),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildParagraph(String text, {required bool indent}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        indent ? '\u3000\u3000$text' : text,
        softWrap: true,
        style: const TextStyle(fontSize: 14, color: Color(0xFF444444), height: 1.6),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Text(
        title,
        softWrap: true,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
      ),
    );
  }

  Widget _buildBulletPoint(String boldTitle, String text, {required bool isZh}) {
    final separator = isZh ? '：' : ': ';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        softWrap: true,
        text: TextSpan(
          style: const TextStyle(fontSize: 14, color: Color(0xFF444444), height: 1.6),
          children: [
            const TextSpan(text: '• '),
            TextSpan(
              text: '$boldTitle$separator',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}
