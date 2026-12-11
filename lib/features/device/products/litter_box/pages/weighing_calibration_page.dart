import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';

class WeighingCalibrationPage extends StatefulWidget {
  const WeighingCalibrationPage({super.key});

  @override
  State<WeighingCalibrationPage> createState() => _WeighingCalibrationPageState();
}

class _WeighingCalibrationPageState extends State<WeighingCalibrationPage> {
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _primaryLight = Color(0xFFF3F0FF);
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF666666);
  static const Color _hintColor = Color(0xFF9E9E9E);

  final PageController _pageController = PageController();
  final TextEditingController _weightCtrl = TextEditingController();

  int _currentStep = 0;
  int? _confirmedWeight;
  bool _isProcessing = false;
  bool _isResending = false;

  bool get _isBusy => _isProcessing || _isResending;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<LitterBoxViewModel>();
      _weightCtrl.text = provider.savedCalibrationWeight.toString();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int targetStep) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentStep = targetStep);
    _pageController.animateToPage(targetStep, duration: const Duration(milliseconds: 280), curve: Curves.easeInOut);
  }

  void _handleBack() {
    if (_isBusy) return;
    if (_currentStep == 1 || _currentStep == 2) {
      _goToStep(_currentStep - 1);
      return;
    }
    context.pop();
  }

  Future<void> _resendPrepareCommand(LitterBoxViewModel provider, S s) async {
    if (_isBusy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isResending = true);
    final success = await provider.startCalibrationStep1();
    if (!mounted) return;
    setState(() => _isResending = false);
    if (success) {
      context.showAppToast(message: s.scaleResendSuccess, type: AppToastType.success);
    }
  }

  Future<void> _resendCalibrationCommand(LitterBoxViewModel provider, S s) async {
    if (_isBusy) return;
    final weight = _confirmedWeight ?? int.tryParse(_weightCtrl.text.trim());
    if (weight == null || weight <= 0) {
      context.showAppToast(message: s.invalidWeightError, type: AppToastType.warning);
      return;
    }

    setState(() => _isResending = true);
    final success = await provider.submitCalibrationStep3(weight);
    if (!mounted) return;
    setState(() => _isResending = false);
    if (success) {
      context.showAppToast(message: s.scaleResendSuccess, type: AppToastType.success);
    }
  }

  Future<void> _nextStep(LitterBoxViewModel provider, S s) async {
    if (_isBusy) return;

    if (_currentStep == 0) {
      setState(() => _isProcessing = true);
      final success = await provider.startCalibrationStep1();
      if (!mounted) return;
      setState(() => _isProcessing = false);
      if (!success) return;
      _goToStep(1);
      return;
    }

    if (_currentStep == 1) {
      final weight = int.tryParse(_weightCtrl.text.trim());
      if (weight == null || weight <= 0) {
        context.showAppToast(message: s.invalidWeightError, type: AppToastType.warning);
        return;
      }
      _confirmedWeight = weight;
      _goToStep(2);
      return;
    }

    if (_currentStep == 2) {
      final weight = _confirmedWeight ?? int.tryParse(_weightCtrl.text.trim());
      if (weight == null || weight <= 0) {
        context.showAppToast(message: s.invalidWeightError, type: AppToastType.warning);
        _goToStep(1);
        return;
      }
      setState(() => _isProcessing = true);
      final success = await provider.submitCalibrationStep3(weight);
      if (!mounted) return;
      setState(() => _isProcessing = false);
      if (!success) return;
      _confirmedWeight = weight;
      _goToStep(3);
      return;
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final provider = context.read<LitterBoxViewModel>();
    final bool canSystemPop = !_isBusy && (_currentStep == 0 || _currentStep == 3);

    return PopScope(
      canPop: canSystemPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _isBusy) return;
        if (_currentStep == 1 || _currentStep == 2) {
          _goToStep(_currentStep - 1);
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: Text(
              s.scaleCalibrationTitle,
              style: const TextStyle(color: _textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textColor, size: 20),
              onPressed: _isBusy ? null : _handleBack,
            ),
          ),
          body: SafeArea(
            child: ResponsiveFormContainer(
              maxWidth: 540,
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [_buildStep1(s), _buildStep2(provider, s), _buildStep3(s), _buildStep4(provider, s)],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            final isActive = _currentStep == index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? 20 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isActive ? _primaryPurple : const Color(0xFFE5E5E5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryPurple,
                              disabledBackgroundColor: _primaryPurple.withValues(alpha: 0.45),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              elevation: 0,
                            ),
                            onPressed: _isBusy ? null : () => _nextStep(provider, s),
                            child: _isProcessing
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : Text(
                                    _currentStep == 3 ? s.done : s.nextStep,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 提示音说明 + 重新下发卡片（不强制拦截，方便未听到声音时一键补发）
  Widget _buildBeepResendCard({required String tipText, required String resendLabel, required VoidCallback onResend}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _primaryPurple.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.volume_up_rounded, size: 18, color: _primaryPurple),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(tipText, style: const TextStyle(fontSize: 13, color: _textColor, height: 1.5)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryPurple,
                side: BorderSide(color: _primaryPurple.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _isBusy ? null : onResend,
              icon: _isResending
                  ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(strokeWidth: 1.8, color: _primaryPurple),
                    )
                  : const Icon(Icons.refresh_rounded, size: 15),
              label: Text(resendLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1(S s) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.scaleStep1Title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textColor),
          ),
          const SizedBox(height: 14),
          Text(s.scaleStep1Desc, style: const TextStyle(fontSize: 14, color: _subTextColor, height: 1.65)),
          const SizedBox(height: 56),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  const Icon(Icons.check_circle, color: _primaryPurple, size: 28),
                  const SizedBox(height: 12),
                  Icon(Icons.crop_square_rounded, size: 84, color: Colors.grey.shade300),
                ],
              ),
              Column(
                children: [
                  const Icon(Icons.cancel, color: Color(0xFFF37474), size: 28),
                  const SizedBox(height: 12),
                  Icon(Icons.dashboard_customize_outlined, size: 84, color: Colors.grey.shade300),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStep2(LitterBoxViewModel provider, S s) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.scaleStep2Title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textColor),
          ),
          const SizedBox(height: 14),
          _buildBeepResendCard(
            tipText: s.scalePrepareBeepTip,
            resendLabel: s.scaleResendCommand,
            onResend: () => _resendPrepareCommand(provider, s),
          ),
          const SizedBox(height: 18),
          Text(s.scaleStep2Desc, style: const TextStyle(fontSize: 13.5, color: _subTextColor, height: 1.6)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 6,
                    style: const TextStyle(fontSize: 18, color: _textColor, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: s.enterWeightInGrams,
                      hintStyle: const TextStyle(color: _hintColor, fontSize: 14, fontWeight: FontWeight.normal),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
                Text(
                  s.gramUnit,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStep3(S s) {
    final displayWeight = _confirmedWeight ?? int.tryParse(_weightCtrl.text.trim()) ?? 0;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.scaleStep3Title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textColor),
          ),
          const SizedBox(height: 14),
          if (displayWeight > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: _primaryLight, borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.scale_rounded, size: 16, color: _primaryPurple),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      s.scaleCurrentWeightLabel(displayWeight),
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: _primaryPurple),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(s.scaleStep3Desc, style: const TextStyle(fontSize: 14, color: _subTextColor, height: 1.65)),
          const SizedBox(height: 52),
          const Center(child: Icon(Icons.local_drink_rounded, size: 96, color: _primaryPurple)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStep4(LitterBoxViewModel provider, S s) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          Text(
            s.scaleStep4Title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textColor),
          ),
          const SizedBox(height: 10),
          Text(
            s.scaleStep4Desc,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: _subTextColor, height: 1.55),
          ),
          const SizedBox(height: 20),
          _buildBeepResendCard(
            tipText: s.scaleFinishBeepTip,
            resendLabel: s.scaleResendCommand,
            onResend: () => _resendCalibrationCommand(provider, s),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 17, color: Color(0xFFD97706)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.scaleRemoveObjectTip,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFB45309)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.album_outlined, size: 84, color: Colors.grey.shade400),
              const SizedBox(width: 24),
              const Column(
                children: [
                  Icon(Icons.check_circle, color: _primaryPurple, size: 36),
                  SizedBox(height: 14),
                  Icon(Icons.pets, size: 48, color: Colors.grey),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
