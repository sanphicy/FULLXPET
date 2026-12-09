import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import 'package:fullxpet/features/health/models/health_stats_dto.dart';

class HealthDatePickerSheet extends StatefulWidget {
  final HealthPeriod period;
  final DateTime initialDate;
  final DateTime minDate;
  final ValueChanged<DateTime> onSelected;

  const HealthDatePickerSheet({
    super.key,
    required this.period,
    required this.initialDate,
    required this.minDate,
    required this.onSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required HealthPeriod period,
    required DateTime initialDate,
    required DateTime minDate,
    required ValueChanged<DateTime> onSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) =>
          HealthDatePickerSheet(period: period, initialDate: initialDate, minDate: minDate, onSelected: onSelected),
    );
  }

  @override
  State<HealthDatePickerSheet> createState() => _HealthDatePickerSheetState();
}

class _HealthDatePickerSheetState extends State<HealthDatePickerSheet> {
  static const Color _primaryPurple = AppTheme.primaryPurple;
  static const Color _primaryLight = Color(0xFFF3F0FF);
  static const Color _bgPage = Color(0xFFF9F9FC);
  static const Color _pillGray = Color(0xFFF0EFF5);
  static const Color _textMain = Color(0xFF333333);
  static const Color _textSub = Color(0xFF666666);
  static const Color _textMuted = Color(0xFF999999);
  static const Color _textDisabled = Color(0xFFD0D0D8);

  late final DateTime _today;
  late final DateTime _minDate;
  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    final normalizedMin = DateTime(widget.minDate.year, widget.minDate.month, widget.minDate.day);
    _minDate = normalizedMin.isAfter(_today) ? _today : normalizedMin;
    _viewYear = widget.initialDate.year;
    _viewMonth = widget.initialDate.month;
  }

  DateTime _weekStart(DateTime dt) {
    final offset = dt.weekday % 7;
    return DateTime(dt.year, dt.month, dt.day - offset);
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInSelectedWeek(DateTime dt) {
    final start = _weekStart(widget.initialDate);
    final end = start.add(const Duration(days: 6));
    return !dt.isBefore(start) && !dt.isAfter(end);
  }

  void _pickAndClose(DateTime date) {
    widget.onSelected(date);
    Navigator.pop(context);
  }

  String _sheetTitle(S s) {
    switch (widget.period) {
      case HealthPeriod.day:
        return s.selectDate;
      case HealthPeriod.week:
        return s.selectWeek;
      case HealthPeriod.month:
        return s.selectMonth;
      case HealthPeriod.year:
        return s.selectYear;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  _sheetTitle(s),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _textMain),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _pickAndClose(_today),
                  style: TextButton.styleFrom(
                    foregroundColor: _primaryPurple,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    widget.period == HealthPeriod.year
                        ? s.thisYear
                        : (widget.period == HealthPeriod.month ? s.thisMonth : s.today),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: _textSub),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
            const SizedBox(height: 8),
            switch (widget.period) {
              HealthPeriod.day || HealthPeriod.week => _buildCalendarView(s),
              HealthPeriod.month => _buildMonthGridView(s),
              HealthPeriod.year => _buildYearGridView(s),
            },
          ],
        ),
      ),
    );
  }

  // ==================== 日 / 周：月历视图 ====================

  Widget _buildCalendarView(S s) {
    final canPrevMonth = _viewYear > _minDate.year || (_viewYear == _minDate.year && _viewMonth > _minDate.month);
    final canNextMonth = _viewYear < _today.year || (_viewYear == _today.year && _viewMonth < _today.month);

    final firstDay = DateTime(_viewYear, _viewMonth, 1);
    final leadingBlanks = firstDay.weekday % 7;
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    final weekHeaders = [
      s.weekdaySun,
      s.weekdayMon,
      s.weekdayTue,
      s.weekdayWed,
      s.weekdayThu,
      s.weekdayFri,
      s.weekdaySat,
    ];
    final minWeekStart = _weekStart(_minDate);
    final maxWeekStart = _weekStart(_today);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: _bgPage, borderRadius: BorderRadius.circular(14)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: canPrevMonth
                    ? () => setState(() {
                        final prev = DateTime(_viewYear, _viewMonth - 1, 1);
                        _viewYear = prev.year;
                        _viewMonth = prev.month;
                      })
                    : null,
                icon: Icon(Icons.chevron_left_rounded, color: canPrevMonth ? _textMain : _textDisabled),
                splashRadius: 18,
              ),
              Text(
                s.yearMonthFormat(_viewMonth, _viewYear),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textMain),
              ),
              IconButton(
                onPressed: canNextMonth
                    ? () => setState(() {
                        final next = DateTime(_viewYear, _viewMonth + 1, 1);
                        _viewYear = next.year;
                        _viewMonth = next.month;
                      })
                    : null,
                icon: Icon(Icons.chevron_right_rounded, color: canNextMonth ? _textMain : _textDisabled),
                splashRadius: 18,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: weekHeaders
              .map(
                (w) => Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textMuted),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (_, index) {
            final dayNum = index - leadingBlanks + 1;
            if (dayNum < 1 || dayNum > daysInMonth) {
              return const SizedBox.shrink();
            }
            final cellDate = DateTime(_viewYear, _viewMonth, dayNum);
            final bool isWeekMode = widget.period == HealthPeriod.week;

            final bool disabled = isWeekMode
                ? (_weekStart(cellDate).isBefore(minWeekStart) || _weekStart(cellDate).isAfter(maxWeekStart))
                : (cellDate.isBefore(_minDate) || cellDate.isAfter(_today));

            final isToday = _isSameDay(cellDate, _today);
            final bool isSelectedDay = !isWeekMode && _isSameDay(cellDate, widget.initialDate);
            final bool isSelectedWeek = isWeekMode && _isInSelectedWeek(cellDate);
            final bool isWeekEdge = isSelectedWeek && (cellDate.weekday % 7 == 0 || cellDate.weekday % 7 == 6);

            Color bgColor = Colors.transparent;
            Color textColor = disabled ? _textDisabled : _textMain;
            BorderRadius radius = BorderRadius.circular(10);

            if (isSelectedDay) {
              bgColor = _primaryPurple;
              textColor = Colors.white;
            } else if (isSelectedWeek) {
              bgColor = isWeekEdge ? _primaryPurple : _primaryLight;
              textColor = isWeekEdge ? Colors.white : _primaryPurple;
              final col = index % 7;
              radius = BorderRadius.horizontal(
                left: col == 0 ? const Radius.circular(10) : Radius.zero,
                right: col == 6 ? const Radius.circular(10) : Radius.zero,
              );
            } else if (isToday) {
              textColor = _primaryPurple;
            }

            return GestureDetector(
              onTap: disabled ? null : () => _pickAndClose(cellDate),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: isSelectedWeek ? 0 : 3),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: radius,
                  border: isToday && !isSelectedDay && !isSelectedWeek
                      ? Border.all(color: _primaryPurple.withValues(alpha: 0.45), width: 1)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$dayNum',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: (isSelectedDay || isSelectedWeek || isToday) ? FontWeight.w700 : FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ==================== 月：3x4 月份网格 ====================

  Widget _buildMonthGridView(S s) {
    final canPrevYear = _viewYear > _minDate.year;
    final canNextYear = _viewYear < _today.year;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: _bgPage, borderRadius: BorderRadius.circular(14)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: canPrevYear ? () => setState(() => _viewYear--) : null,
                icon: Icon(Icons.chevron_left_rounded, color: canPrevYear ? _textMain : _textDisabled),
                splashRadius: 18,
              ),
              Text(
                s.yearFormat(_viewYear),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textMain),
              ),
              IconButton(
                onPressed: canNextYear ? () => setState(() => _viewYear++) : null,
                icon: Icon(Icons.chevron_right_rounded, color: canNextYear ? _textMain : _textDisabled),
                splashRadius: 18,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.9,
          ),
          itemBuilder: (_, index) {
            final month = index + 1;
            final isFuture = _viewYear > _today.year || (_viewYear == _today.year && month > _today.month);
            final isBeforeMin = _viewYear < _minDate.year || (_viewYear == _minDate.year && month < _minDate.month);
            final disabled = isFuture || isBeforeMin;
            final isSelected = widget.initialDate.year == _viewYear && widget.initialDate.month == month;

            return GestureDetector(
              onTap: disabled
                  ? null
                  : () {
                      final isCurMonth = _viewYear == _today.year && month == _today.month;
                      final target = DateTime(_viewYear, month, isCurMonth ? _today.day : 1);
                      _pickAndClose(target.isBefore(_minDate) ? _minDate : target);
                    },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? _primaryPurple : _bgPage,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? _primaryPurple : _pillGray),
                ),
                alignment: Alignment.center,
                child: Text(
                  s.monthFormat(month),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: disabled ? _textDisabled : (isSelected ? Colors.white : _textMain),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ==================== 年：按可用范围动态生成年份网格 ====================

  Widget _buildYearGridView(S s) {
    final yearCount = (_today.year - _minDate.year + 1).clamp(1, 10);
    final years = List.generate(yearCount, (i) => _today.year - i);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: years.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.8,
      ),
      itemBuilder: (_, index) {
        final year = years[index];
        final isSelected = widget.initialDate.year == year;

        return GestureDetector(
          onTap: () {
            final target = year == _today.year ? _today : (year == _minDate.year ? _minDate : DateTime(year, 1, 1));
            _pickAndClose(target);
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? _primaryPurple : _bgPage,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isSelected ? _primaryPurple : _pillGray),
            ),
            alignment: Alignment.center,
            child: Text(
              s.yearFormat(year),
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : _textMain,
              ),
            ),
          ),
        );
      },
    );
  }
}
