import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import '../models/feeder_thing_model.dart';
import '../viewmodels/feeder_viewmodel.dart';

class FeederControlBoard extends StatelessWidget {
  const FeederControlBoard({super.key});

  static const Color _primary = Color(0xFF917CEE);
  static const Color _primaryLight = Color(0xFFF3F0FF);
  static const Color _pillGray = Color(0xFFF0EFF5);
  static const Color _cardBg = Colors.white;
  static const Color _textMain = Color(0xFF333333);
  static const Color _textSub = Color(0xFF666666);
  static const Color _textMuted = Color(0xFF8E8E9A);

  void _showModeHelpDialog(BuildContext context) {
    final s = S.of(context)!;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.workModeHelpTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _textMain),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHelpItem(s.feederModeOpen, s.openModeHelp),
                        const Divider(height: 20, color: Color(0xFFF0EFF5)),
                        _buildHelpItem(s.feederModeInfrared, s.infraredModeHelp),
                        const Divider(height: 20, color: Color(0xFFF0EFF5)),
                        _buildHelpItem(s.feederModeFaceAi, s.faceAiModeHelp),
                        const Divider(height: 20, color: Color(0xFFF0EFF5)),
                        _buildHelpItem(s.timerModeHelp, s.timerModeHelpDesc),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(s.iUnderstand, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHelpItem(String title, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: _textMain),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Text(desc, style: const TextStyle(fontSize: 12, color: _textSub, height: 1.45)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<FeederViewModel>();
    final timerRange = vm.singleTimerRange;
    final String timerBadgeText = timerRange != null
        ? s.timerBadge('${timerRange.start}-${timerRange.end}')
        : s.timerEnabled;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: const Color(0xFF181828).withValues(alpha: 0.03), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.workMode,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _textSub),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _showModeHelpDialog(context),
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.help_outline_rounded, size: 16, color: _textMuted),
                ),
              ),
              if (vm.isTimerEnabled) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: _primaryLight, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        timerBadgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _primary),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildModePill(
                title: s.feederModeOpen,
                icon: Icons.lock_open_rounded,
                isActive: vm.currentMode == FeederMode.open,
                onTap: () => vm.switchMode(FeederMode.open),
              ),
              const SizedBox(width: 10),
              _buildModePill(
                title: s.feederModeInfrared,
                icon: Icons.sensors_rounded,
                isActive: vm.currentMode == FeederMode.infrared,
                onTap: () => vm.switchMode(FeederMode.infrared),
              ),
              const SizedBox(width: 10),
              _buildModePill(
                title: s.feederModeFaceAi,
                icon: Icons.pets_rounded,
                isActive: vm.currentMode == FeederMode.faceAi,
                onTap: () => vm.switchMode(FeederMode.faceAi),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModePill({
    required String title,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 102,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: isActive ? _primary : _pillGray,
            borderRadius: BorderRadius.circular(22),
            boxShadow: isActive
                ? [BoxShadow(color: _primary.withValues(alpha: 0.26), blurRadius: 12, offset: const Offset(0, 5))]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(icon, color: isActive ? _primary : Colors.grey.shade500, size: 21),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.15,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? Colors.white : _textSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
