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
  final Color barColor;

  const HealthBarChart({super.key, required this.items, required this.unit, this.barColor = AppTheme.primaryPurple});

  @override
  State<HealthBarChart> createState() => _HealthBarChartState();
}

class _HealthBarChartState extends State<HealthBarChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant HealthBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _selectedIndex = null;
    }
  }

  String _formatVal(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final items = widget.items;
    if (items.isEmpty) {
      return SizedBox(
        height: 170,
        child: Center(
          child: Text(s.noTrendData, style: const TextStyle(fontSize: 13, color: Color(0xFF999999))),
        ),
      );
    }

    double maxVal = 0;
    for (final item in items) {
      if (item.value > maxVal) maxVal = item.value;
    }
    if (maxVal <= 0) maxVal = 1;

    final int count = items.length;
    final bool compact = count > 14;
    final int labelStep = count <= 12 ? 1 : (count <= 24 ? 3 : 5);
    final selected = (_selectedIndex != null && _selectedIndex! >= 0 && _selectedIndex! < count)
        ? items[_selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 26,
          child: selected != null
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.barColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${selected.tooltipTitle}: ${_formatVal(selected.value)} ${widget.unit}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.barColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 148,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(count, (index) {
              final item = items[index];
              final ratio = (item.value / maxVal).clamp(0.0, 1.0);
              final isSelected = _selectedIndex == index;
              final showLabel = index == 0 || index == count - 1 || index % labelStep == 0;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedIndex = isSelected ? null : index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (!compact && item.value > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _formatVal(item.value),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? widget.barColor : const Color(0xFF999999),
                              ),
                            ),
                          ),
                        ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: compact ? 5 : (count <= 7 ? 16 : 10),
                        height: item.value <= 0 ? 4 : (104 * ratio).clamp(6.0, 104.0),
                        decoration: BoxDecoration(
                          color: item.value <= 0
                              ? const Color(0xFFEDEDF2)
                              : (isSelected ? widget.barColor : widget.barColor.withValues(alpha: 0.72)),
                          borderRadius: BorderRadius.circular(compact ? 3 : 6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 14,
                        child: showLabel
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? widget.barColor : const Color(0xFF888888),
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
