import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/common/widgets/skeleton_box.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/health/models/health_stats_dto.dart';
import 'package:fullxpet/features/health/providers/health_stats_provider.dart';
import 'package:fullxpet/features/health/widgets/health_bar_chart.dart';
import 'package:fullxpet/features/health/widgets/health_date_picker_sheet.dart';
import 'package:fullxpet/features/health/widgets/health_device_picker_sheet.dart';
import 'package:fullxpet/routes/app_router.dart';

class HealthStatsPage extends StatefulWidget {
  const HealthStatsPage({super.key});

  @override
  State<HealthStatsPage> createState() => _HealthStatsPageState();
}

class _HealthStatsPageState extends State<HealthStatsPage> {
  static const Color _primaryPurple = AppTheme.primaryPurple;
  static const Color _bgPage = Color(0xFFF9F9FC);
  static const Color _pillGray = Color(0xFFF0EFF5);
  static const Color _onlineColor = Color(0xFF8CC152);
  static const Color _offlineColor = Color(0xFFF39191);
  static const Color _textMain = Color(0xFF333333);
  static const Color _textSub = Color(0xFF666666);
  static const Color _textMuted = Color(0xFF999999);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final devices = context.read<DeviceProvider>().devices;
      context.read<HealthStatsProvider>().syncDevices(_supportedDevices(devices));
    });
  }

  List<DeviceItemDto> _supportedDevices(List<DeviceItemDto> all) {
    return all
        .where((d) => ProductConstants.isLitterBox(d.productId) || ProductConstants.isFeeder(d.productId))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final deviceProvider = context.watch<DeviceProvider>();
    final devices = _supportedDevices(deviceProvider.devices);
    final vm = context.watch<HealthStatsProvider>();

    if (devices.isEmpty) {
      if (vm.selectedDeviceId.isNotEmpty || vm.stats != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.read<HealthStatsProvider>().syncDevices(const []);
        });
      }
    } else if (!devices.any((d) => d.deviceId == vm.selectedDeviceId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<HealthStatsProvider>().syncDevices(devices);
      });
    }

    final currentDevice = devices.where((d) => d.deviceId == vm.selectedDeviceId).firstOrNull ?? devices.firstOrNull;
    final currentImageUrl = currentDevice != null ? deviceProvider.resolveImageUrl(currentDevice) : '';

    return Scaffold(
      backgroundColor: _bgPage,
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.healthStats,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _textMain),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (currentDevice != null) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => HealthDevicePickerSheet.show(
                          context,
                          devices: devices,
                          selectedDeviceId: vm.selectedDeviceId,
                          deviceProvider: deviceProvider,
                          onSelected: vm.selectDevice,
                        ),
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 150),
                          padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFE5E5EC)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildMiniDeviceThumb(currentImageUrl, currentDevice.online),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  currentDevice.nickname.isNotEmpty ? currentDevice.nickname : s.smartDevice,
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: _textMain),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(Icons.keyboard_arrow_down_rounded, size: 17, color: _textSub),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (devices.isEmpty)
                Expanded(child: _buildNoDeviceEmpty(context, s))
              else ...[
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _buildPeriodBar(s, vm)),
                const SizedBox(height: 8),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _buildDateNavigator(vm)),
                const SizedBox(height: 8),
                Expanded(
                  child: RefreshIndicator(
                    color: _primaryPurple,
                    onRefresh: () => vm.fetchStats(),
                    child: _buildContent(s, vm),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniDeviceThumb(String imageUrl, bool isOnline) {
    final fallbackDot = Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: isOnline ? _onlineColor : _offlineColor, shape: BoxShape.circle),
      ),
    );

    if (imageUrl.isEmpty) return fallbackDot;

    return Container(
      width: 22,
      height: 22,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(color: _bgPage, borderRadius: BorderRadius.circular(7)),
      child: Image.network(
        imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Center(
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: isOnline ? _onlineColor : _offlineColor, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }

  Widget _buildNoDeviceEmpty(BuildContext context, S s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded, size: 68, color: Colors.grey.shade300),
            const SizedBox(height: 14),
            Text(
              s.noStatsDevice,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textMain),
            ),
            const SizedBox(height: 6),
            Text(
              s.noStatsDeviceSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _textMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryPurple,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              onPressed: () => context.push(AppRoutes.deviceAddSearch),
              child: Text(
                s.goAddDevice,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodBar(S s, HealthStatsProvider vm) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: _pillGray, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: HealthPeriod.values.map((p) {
          final selected = vm.period == p;
          return Expanded(
            child: GestureDetector(
              onTap: () => vm.selectPeriod(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.white.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : const [],
                ),
                alignment: Alignment.center,
                child: Text(
                  p.getLocalizedLabel(s),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? _primaryPurple : _textSub,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateNavigator(HealthStatsProvider vm) {
    return Row(
      children: [
        IconButton(
          onPressed: vm.canGoPrev ? () => vm.shiftDate(-1) : null,
          icon: Icon(Icons.chevron_left_rounded, color: vm.canGoPrev ? _textMain : const Color(0xFFD5D5DC)),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          splashRadius: 20,
        ),
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: () => HealthDatePickerSheet.show(
                context,
                period: vm.period,
                initialDate: vm.anchorDate,
                minDate: vm.minAvailableDate,
                onSelected: vm.selectDate,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _pillGray),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 13, color: _primaryPurple),
                    const SizedBox(width: 5),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          vm.dateRangeTitle,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: _textMain),
                          maxLines: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: _textSub),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: vm.canGoNext ? () => vm.shiftDate(1) : null,
          icon: Icon(Icons.chevron_right_rounded, color: vm.canGoNext ? _textMain : const Color(0xFFD5D5DC)),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          splashRadius: 20,
        ),
      ],
    );
  }

  Widget _buildContent(S s, HealthStatsProvider vm) {
    if (vm.isLoading && vm.stats == null) return _buildSkeleton();

    if (vm.loadError.isNotEmpty && vm.stats == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: [
          const SizedBox(height: 90),
          Icon(Icons.cloud_off_rounded, size: 52, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Center(
            child: Text(vm.loadError, style: const TextStyle(fontSize: 13, color: _textSub)),
          ),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryPurple,
                side: const BorderSide(color: _primaryPurple),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () => vm.fetchStats(),
              child: Text(s.reload),
            ),
          ),
        ],
      );
    }

    final stats = vm.stats;
    if (stats == null) return const SizedBox.shrink();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        if (vm.isFeeder) ...[
          _buildFeederSummaryCards(s, stats),
          if (stats.summary.feedAmountG > 0) ...[
            const SizedBox(height: 12),
            _buildFeedAttributionCard(s, stats.summary),
          ],
        ] else
          _buildLitterBoxSummaryCards(s, stats),
        const SizedBox(height: 14),
        _buildChartCard(s, vm, stats),
      ],
    );
  }

  Widget _buildLitterBoxSummaryCards(S s, HealthStatsDto stats) {
    final sum = stats.summary;
    final c = stats.comparison;
    final hasWeight = sum.weightKgSnapshot != null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildMetricCard(
              title: s.toiletTimes,
              value: '${sum.toiletCount}',
              unit: s.timesUnit,
              deltaText: _formatDelta(s, c.baselineLabel(s), c.toiletCountDelta, s.timesUnit, c.toiletCountDeltaPct),
              deltaPositive: c.toiletCountDelta >= 0,
              isNeutral: c.toiletCountDelta == 0 && c.toiletCountDeltaPct == null,
            ),
          ),
          if (hasWeight) ...[
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: s.latestWeight,
                value: sum.weightKgSnapshot!.toStringAsFixed(2),
                unit: s.kgUnit,
                deltaText: c.weightKgDelta != null
                    ? _formatDelta(
                        s,
                        c.baselineLabel(s),
                        c.weightKgDelta!,
                        s.kgUnit,
                        c.weightKgDeltaPct,
                        isDecimal: true,
                      )
                    : null,
                deltaPositive: (c.weightKgDelta ?? 0) >= 0,
                isNeutral: c.weightKgDelta == 0 && c.weightKgDeltaPct == null,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeederSummaryCards(S s, HealthStatsDto stats) {
    final sum = stats.summary;
    final c = stats.comparison;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildMetricCard(
              title: s.totalFeedAmount,
              value: sum.feedAmountG.round().toString(),
              unit: s.gramUnit,
              deltaText: _formatDelta(s, c.baselineLabel(s), c.feedAmountGDelta, s.gramUnit, c.feedAmountGDeltaPct),
              deltaPositive: c.feedAmountGDelta >= 0,
              isNeutral: c.feedAmountGDelta == 0 && c.feedAmountGDeltaPct == null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildMetricCard(
              title: s.feedCount,
              value: '${sum.feedCount}',
              unit: s.timesUnit,
              deltaText: _formatDelta(s, c.baselineLabel(s), c.feedCountDelta, s.timesUnit, c.feedCountDeltaPct),
              deltaPositive: c.feedCountDelta >= 0,
              isNeutral: c.feedCountDelta == 0 && c.feedCountDeltaPct == null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String unit,
    String? deltaText,
    bool deltaPositive = true,
    bool isNeutral = false,
  }) {
    final Color deltaFg = isNeutral ? _textMuted : (deltaPositive ? const Color(0xFF2E9E6B) : const Color(0xFFE56B6F));
    final Color deltaBg = isNeutral ? _bgPage : (deltaPositive ? const Color(0xFFEDF8F2) : const Color(0xFFFFF1F1));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _pillGray),
        boxShadow: [
          BoxShadow(color: const Color(0xFF181828).withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 12,
                decoration: BoxDecoration(color: _primaryPurple, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _textSub),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: _textMain),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textMuted),
              ),
            ],
          ),
          if (deltaText != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(color: deltaBg, borderRadius: BorderRadius.circular(8)),
              child: Text(
                deltaText,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: deltaFg, height: 1.25),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedAttributionCard(S s, HealthSummaryDto summary) {
    final total = summary.feedAmountG;
    final attributed = summary.attributedFeedAmountG.clamp(0.0, total);
    final unallocated = summary.unallocatedFeedAmountG.clamp(0.0, total);
    final ratio = total > 0 ? (attributed / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _pillGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  s.attributedFeed(attributed.round()),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primaryPurple),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  s.unattributedFeed(unallocated.round()),
                  style: const TextStyle(fontSize: 12, color: _textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: _pillGray,
              valueColor: const AlwaysStoppedAnimation<Color>(_primaryPurple),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveSeriesLabel(S s, HealthPeriod period, HealthSeriesItemDto item) {
    if (period == HealthPeriod.week) {
      final dt = DateTime.tryParse(item.bucket);
      if (dt != null) {
        return switch (dt.weekday) {
          DateTime.monday => s.mon,
          DateTime.tuesday => s.tue,
          DateTime.wednesday => s.wed,
          DateTime.thursday => s.thu,
          DateTime.friday => s.fri,
          DateTime.saturday => s.sat,
          DateTime.sunday => s.sun,
          _ => item.bucketLabel,
        };
      }
      return switch (item.bucketLabel.trim()) {
        '周一' => s.mon,
        '周二' => s.tue,
        '周三' => s.wed,
        '周四' => s.thu,
        '周五' => s.fri,
        '周六' => s.sat,
        '周日' => s.sun,
        _ => item.bucketLabel.isNotEmpty ? item.bucketLabel : item.bucket,
      };
    }
    if (period == HealthPeriod.year) {
      final parts = item.bucket.split('-');
      final month = parts.length >= 2 ? int.tryParse(parts[1]) : null;
      if (month != null && month >= 1 && month <= 12) {
        return s.monthFormat(month);
      }
    }
    return item.bucketLabel.isNotEmpty ? item.bucketLabel : item.bucket;
  }

  Widget _buildChartCard(S s, HealthStatsProvider vm, HealthStatsDto stats) {
    final bool useHourly = vm.period == HealthPeriod.day && stats.hourly != null && stats.hourly!.isNotEmpty;
    final String unit = vm.isFeeder
        ? (vm.feederMetric == FeederChartMetric.amount ? s.gramUnit : s.timesUnit)
        : s.timesUnit;

    final List<HealthBarItem> barItems = useHourly
        ? stats.hourly!.map((h) {
            final double val = vm.isFeeder
                ? (vm.feederMetric == FeederChartMetric.amount ? h.feedAmountG : h.feedCount.toDouble())
                : h.toiletCount.toDouble();
            final shortHour = h.hour.length >= 2 ? h.hour.substring(0, 2) : h.hour;
            return HealthBarItem(label: shortHour, tooltipTitle: h.hour, value: val);
          }).toList()
        : stats.series.map((item) {
            final double val = vm.isFeeder
                ? (vm.feederMetric == FeederChartMetric.amount ? item.feedAmountG : item.feedCount.toDouble())
                : item.toiletCount.toDouble();
            final label = _resolveSeriesLabel(s, vm.period, item);
            return HealthBarItem(
              label: label,
              tooltipTitle: label.isNotEmpty && label != item.bucket ? '${item.bucket} ($label)' : item.bucket,
              value: val,
            );
          }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _pillGray),
        boxShadow: [
          BoxShadow(color: const Color(0xFF181828).withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  useHourly ? s.todayHourlyDistribution : s.periodTrend(vm.period.getLocalizedLabel(s)),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: _textMain),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (vm.isFeeder) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: _pillGray, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMiniToggle(
                        s.feedAmount,
                        vm.feederMetric == FeederChartMetric.amount,
                        () => vm.setFeederMetric(FeederChartMetric.amount),
                      ),
                      _buildMiniToggle(
                        s.countLabel,
                        vm.feederMetric == FeederChartMetric.count,
                        () => vm.setFeederMetric(FeederChartMetric.count),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (vm.period == HealthPeriod.day && !useHourly)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(s.hourlyOnlyToday, style: const TextStyle(fontSize: 11, color: _textMuted)),
            ),
          const SizedBox(height: 12),
          HealthBarChart(items: barItems, unit: unit),
        ],
      ),
    );
  }

  Widget _buildMiniToggle(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? _primaryPurple : _textSub,
          ),
        ),
      ),
    );
  }

  String? _formatDelta(S s, String prefix, double delta, String unit, double? pct, {bool isDecimal = false}) {
    if (delta == 0 && pct == null) return '$prefix ${s.flat}';
    final sign = delta > 0 ? '+' : '';
    final valStr = isDecimal ? delta.toStringAsFixed(2) : delta.round().toString();
    final pctStr = pct != null ? ' (${pct > 0 ? '+' : ''}${pct.toStringAsFixed(1)}%)' : '';
    return '$prefix $sign$valStr$unit$pctStr';
  }

  Widget _buildSkeleton() {
    return SkeletonPulse(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Expanded(child: _skeletonCard(height: 104)),
              const SizedBox(width: 12),
              Expanded(child: _skeletonCard(height: 104)),
            ],
          ),
          const SizedBox(height: 14),
          _skeletonCard(height: 220),
        ],
      ),
    );
  }

  Widget _skeletonCard({required double height}) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _pillGray),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 72, height: 14, borderRadius: 6),
          SizedBox(height: 14),
          SkeletonBox(width: 110, height: 24, borderRadius: 8),
        ],
      ),
    );
  }
}
