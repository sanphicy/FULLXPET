import 'package:flutter/material.dart';
import 'package:fullxpet/common/config/app_constants.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';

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

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.aboutUs,
        backgroundColor: _isScrolled ? AppColors.primaryLight : AppColors.pageBg,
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
            AppCard(
              borderRadius: 14,
              padding: const EdgeInsets.all(16),
              borderColor: AppColors.primary.withValues(alpha: 0.2),
              showShadow: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.email_outlined, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SelectableText.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 14, color: AppColors.textMain),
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
                      const Icon(Icons.language_outlined, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SelectableText.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 14, color: AppColors.textMain),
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
        style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Text(
        title,
        softWrap: true,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain),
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
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
          children: [
            const TextSpan(text: '• '),
            TextSpan(
              text: '$boldTitle$separator',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}
