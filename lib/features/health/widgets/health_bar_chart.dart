import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';

class HealthBarItem {
  final String label;
  final String tooltipTitle;
  final double value;

  const HealthBarItem({required this.label, required this.tooltipTitle, required this.value});
}

class HealthBarChart extends StatefulWidget {
  final List<HealthBarItem> items;
  final String unit;
  final bool isDecimal;

  const HealthBarChart({super.key, required this.items, required this.unit, this.isDecimal = false});

  @override
  State<HealthBarChart> createState() => _HealthBarChartState();
}

class _HealthBarChartState extends State<HealthBarChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant HealthBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _selectedIndex = null;
    }
  }

  String _formatVal(double v) {
    if (widget.isDecimal) {
      return v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    }
    return v.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      final s = S.of(context)!;
      return SizedBox(
        height: 160,
        child: Center(
          child: Text(s.noTrendData, style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
        ),
      );
    }

    final maxVal = widget.items.fold<double>(0, (prev, e) => math.max(prev, e.value));
    final safeMax = maxVal <= 0 ? 1.0 : maxVal;
    final selected = (_selectedIndex != null && _selectedIndex! < widget.items.length)
        ? widget.items[_selectedIndex!]
        : null;

    final int count = widget.items.length;
    final bool dense = count > 14;
    final int labelStep = count > 20 ? 4 : (count > 12 ? 2 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selected != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: const Color(0xFFF3F0FF), borderRadius: BorderRadius.circular(10)),
              child: Text(
                '${selected.tooltipTitle}：${_formatVal(selected.value)}${widget.unit}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryPurple),
              ),
            ),
          )
        else
          const SizedBox(height: 4),
        SizedBox(
          height: 176,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(count, (index) {
              final item = widget.items[index];
              final ratio = (item.value / safeMax).clamp(0.0, 1.0);
              final isSelected = _selectedIndex == index;
              final showLabel = index % labelStep == 0 || index == count - 1;
              final barHeight = item.value > 0 ? math.max(8.0, ratio * 108.0) : 4.0;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedIndex = isSelected ? null : index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (!dense && item.value > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _formatVal(item.value),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? AppTheme.primaryPurple : const Color(0xFF888888),
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: dense ? 6 : 16,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: item.value <= 0
                              ? const Color(0xFFECEBF2)
                              : (isSelected ? AppTheme.primaryPurple : AppTheme.primaryPurple.withValues(alpha: 0.72)),
                          borderRadius: BorderRadius.circular(dense ? 3 : 6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 18,
                        child: showLabel
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected ? AppTheme.primaryPurple : const Color(0xFF999999),
                                  ),
                                  maxLines: 1,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
