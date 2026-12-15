import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';

class PlasmaScheduleSheet {
  static Future<void> show(BuildContext context, LitterBoxViewModel vm, S s) {
    return AppBottomSheet.show<void>(
      context,
      builder: (_) => _PlasmaScheduleSheetBody(vm: vm, s: s),
    );
  }
}

class _PlasmaScheduleSheetBody extends StatefulWidget {
  final LitterBoxViewModel vm;
  final S s;

  const _PlasmaScheduleSheetBody({required this.vm, required this.s});

  @override
  State<_PlasmaScheduleSheetBody> createState() =>
      _PlasmaScheduleSheetBodyState();
}

class _PlasmaScheduleSheetBodyState extends State<_PlasmaScheduleSheetBody> {
  static final List<int> _normalRunMinList = List.generate(120, (i) => i + 1);
  static final List<int> _normalOutMinList = List.generate(360, (i) => i + 1);
  static final List<int> _fineRunMinList = List.generate(121, (i) => i);
  static final List<int> _fineOutMinList = List.generate(361, (i) => i);
  static final List<int> _secList = List.generate(59, (i) => i + 1);

  late bool _isAlwaysOn;
  bool _isFineGrained = false;
  late int _runMinutes;
  late int _runSeconds;
  late int _outMinutes;
  late int _outSeconds;

  late FixedExtentScrollController _runMinCtrl;
  late FixedExtentScrollController _runSecCtrl;
  late FixedExtentScrollController _outMinCtrl;
  late FixedExtentScrollController _outSecCtrl;
  int _wheelVersion = 0;

  @override
  void initState() {
    super.initState();
    final currentSched = widget.vm.plasmaSchedule;
    _isAlwaysOn = widget.vm.isPlasmaAlwaysOn;

    final int initialRunTotal = _isAlwaysOn
        ? 3600
        : (currentSched['runTime'] ?? 3600);
    final int initialOutTotal = _isAlwaysOn
        ? 1800
        : (currentSched['outTime'] ?? 1800);

    _runMinutes = initialRunTotal ~/ 60;
    _runSeconds = initialRunTotal % 60;
    _outMinutes = initialOutTotal ~/ 60;
    _outSeconds = initialOutTotal % 60;

    if (_runSeconds > 0 ||
        _outSeconds > 0 ||
        (_runMinutes == 0 && initialRunTotal > 0) ||
        (_outMinutes == 0 && initialOutTotal > 0)) {
      _isFineGrained = true;
    }
    if (_runSeconds == 0) _runSeconds = 30;
    if (_outSeconds == 0) _outSeconds = 30;

    _createControllers();
  }

  void _createControllers() {
    if (_isFineGrained) {
      _runMinCtrl = FixedExtentScrollController(
        initialItem: _runMinutes.clamp(0, 120),
      );
      _outMinCtrl = FixedExtentScrollController(
        initialItem: _outMinutes.clamp(0, 360),
      );
    } else {
      _runMinCtrl = FixedExtentScrollController(
        initialItem: (_runMinutes - 1).clamp(0, 119),
      );
      _outMinCtrl = FixedExtentScrollController(
        initialItem: (_outMinutes - 1).clamp(0, 359),
      );
    }
    _runSecCtrl = FixedExtentScrollController(
      initialItem: (_runSeconds - 1).clamp(0, 58),
    );
    _outSecCtrl = FixedExtentScrollController(
      initialItem: (_outSeconds - 1).clamp(0, 58),
    );
  }

  void _rebuildControllers() {
    final oldRunMin = _runMinCtrl;
    final oldRunSec = _runSecCtrl;
    final oldOutMin = _outMinCtrl;
    final oldOutSec = _outSecCtrl;

    _createControllers();
    _wheelVersion++;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      oldRunMin.dispose();
      oldRunSec.dispose();
      oldOutMin.dispose();
      oldOutSec.dispose();
    });
  }

  @override
  void dispose() {
    _runMinCtrl.dispose();
    _runSecCtrl.dispose();
    _outMinCtrl.dispose();
    _outSecCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentRunMinList = _isFineGrained
        ? _fineRunMinList
        : _normalRunMinList;
    final currentOutMinList = _isFineGrained
        ? _fineOutMinList
        : _normalOutMinList;

    final currentRunTotalSec = _isFineGrained
        ? (_runMinutes * 60 + _runSeconds)
        : (_runMinutes * 60);
    final currentOutTotalSec = _isFineGrained
        ? (_outMinutes * 60 + _outSeconds)
        : (_outMinutes * 60);
    final bool isTooShort =
        !_isAlwaysOn && (currentRunTotalSec < 30 || currentOutTotalSec < 30);

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  widget.s.cancel,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                widget.s.plasmaWorkMode,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMain,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  if (_isAlwaysOn) {
                    widget.vm.setPlasmaSchedule(runSeconds: 0, outSeconds: 0);
                  } else {
                    widget.vm.setPlasmaSchedule(
                      runSeconds: currentRunTotalSec,
                      outSeconds: currentOutTotalSec,
                    );
                  }
                },
                child: Text(
                  widget.s.confirm,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.pageBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: RadioGroup<bool>(
              groupValue: _isAlwaysOn,
              onChanged: (bool? val) {
                if (val == null || val == _isAlwaysOn) return;
                setState(() {
                  _isAlwaysOn = val;
                  if (!_isAlwaysOn) {
                    _rebuildControllers();
                  }
                });
              },
              child: Column(
                children: [
                  RadioListTile<bool>(
                    value: true,
                    activeColor: AppColors.primary,
                    title: Text(
                      widget.s.alwaysOnMode,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMain,
                      ),
                    ),
                    subtitle: Text(
                      widget.s.alwaysOnSubtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                  const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: AppColors.dividerLight,
                  ),
                  RadioListTile<bool>(
                    value: false,
                    activeColor: AppColors.primary,
                    title: Text(
                      widget.s.cycleMode,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMain,
                      ),
                    ),
                    subtitle: Text(
                      widget.s.cycleSubtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_isAlwaysOn) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.s.fineTuneSeconds,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Switch(
                  value: _isFineGrained,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() {
                      _isFineGrained = val;
                      if (!_isFineGrained) {
                        if (_runMinutes == 0) _runMinutes = 1;
                        if (_outMinutes == 0) _outMinutes = 1;
                      }
                      _rebuildControllers();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              key: ValueKey(_wheelVersion),
              children: [
                Expanded(
                  child: _buildTimePickerColumn(
                    title: widget.s.runTime,
                    minuteCtrl: _runMinCtrl,
                    secondCtrl: _runSecCtrl,
                    minList: currentRunMinList,
                    secList: _secList,
                    showSeconds: _isFineGrained,
                    onMinChanged: (idx) =>
                        setState(() => _runMinutes = currentRunMinList[idx]),
                    onSecChanged: (idx) =>
                        setState(() => _runSeconds = _secList[idx]),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTimePickerColumn(
                    title: widget.s.restTime,
                    minuteCtrl: _outMinCtrl,
                    secondCtrl: _outSecCtrl,
                    minList: currentOutMinList,
                    secList: _secList,
                    showSeconds: _isFineGrained,
                    onMinChanged: (idx) =>
                        setState(() => _outMinutes = currentOutMinList[idx]),
                    onSecChanged: (idx) =>
                        setState(() => _outSeconds = _secList[idx]),
                  ),
                ),
              ],
            ),
            if (isTooShort) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningBgSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: AppColors.warningAmber,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.s.shortCycleWarning,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.warningText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTimePickerColumn({
    required String title,
    required FixedExtentScrollController minuteCtrl,
    required FixedExtentScrollController secondCtrl,
    required List<int> minList,
    required List<int> secList,
    required bool showSeconds,
    required ValueChanged<int> onMinChanged,
    required ValueChanged<int> onSecChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.pageBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dividerLight),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 34,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        controller: minuteCtrl,
                        itemExtent: 34,
                        physics: const FixedExtentScrollPhysics(),
                        onSelectedItemChanged: onMinChanged,
                        childDelegate: ListWheelChildBuilderDelegate(
                          childCount: minList.length,
                          builder: (context, index) => Center(
                            child: Text(
                              '${minList[index]} ${widget.s.minuteUnit}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (showSeconds)
                      Expanded(
                        child: ListWheelScrollView.useDelegate(
                          controller: secondCtrl,
                          itemExtent: 34,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: onSecChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: secList.length,
                            builder: (context, index) => Center(
                              child: Text(
                                '${secList[index]} ${widget.s.secondsUnit}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
