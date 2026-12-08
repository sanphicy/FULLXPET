import 'package:fullxpet/common/l10n/app_localizations.dart';

enum HealthPeriod {
  day('day', '日'),
  week('week', '周'),
  month('month', '月'),
  year('year', '年');

  final String apiValue;
  final String label;
  const HealthPeriod(this.apiValue, this.label);

  String getLocalizedLabel(S s) {
    switch (this) {
      case HealthPeriod.day:
        return s.periodDay;
      case HealthPeriod.week:
        return s.periodWeek;
      case HealthPeriod.month:
        return s.periodMonth;
      case HealthPeriod.year:
        return s.periodYear;
    }
  }
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.round() ?? fallback;
  return fallback;
}

double _toDouble(dynamic v, [double fallback = 0.0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

double? _toNullableDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

class HealthStatsDto {
  final String deviceId;
  final String period;
  final String timezone;
  final String anchorDate;
  final String periodStart;
  final String periodEnd;
  final String bucketUnit;
  final HealthSummaryDto summary;
  final HealthComparisonDto comparison;
  final List<HealthSeriesItemDto> series;
  final List<HealthHourlyItemDto>? hourly;
  final HealthDataCoverageDto? dataCoverage;

  const HealthStatsDto({
    required this.deviceId,
    required this.period,
    required this.timezone,
    required this.anchorDate,
    required this.periodStart,
    required this.periodEnd,
    required this.bucketUnit,
    required this.summary,
    required this.comparison,
    required this.series,
    this.hourly,
    this.dataCoverage,
  });

  factory HealthStatsDto.fromJson(Map<String, dynamic> json) {
    final seriesRaw = json['series'] as List?;
    final hourlyRaw = json['hourly'] as List?;
    return HealthStatsDto(
      deviceId: json['deviceId']?.toString() ?? '',
      period: json['period']?.toString() ?? 'day',
      timezone: json['timezone']?.toString() ?? '',
      anchorDate: json['anchorDate']?.toString() ?? '',
      periodStart: json['periodStart']?.toString() ?? '',
      periodEnd: json['periodEnd']?.toString() ?? '',
      bucketUnit: json['bucketUnit']?.toString() ?? '',
      summary: HealthSummaryDto.fromJson(
        json['summary'] is Map<String, dynamic> ? json['summary'] as Map<String, dynamic> : const {},
      ),
      comparison: HealthComparisonDto.fromJson(
        json['comparison'] is Map<String, dynamic> ? json['comparison'] as Map<String, dynamic> : const {},
      ),
      series: [
        if (seriesRaw != null)
          for (final item in seriesRaw)
            if (item is Map<String, dynamic>) HealthSeriesItemDto.fromJson(item),
      ],
      hourly: hourlyRaw == null
          ? null
          : [
              for (final item in hourlyRaw)
                if (item is Map<String, dynamic>) HealthHourlyItemDto.fromJson(item),
            ],
      dataCoverage: json['dataCoverage'] is Map<String, dynamic>
          ? HealthDataCoverageDto.fromJson(json['dataCoverage'] as Map<String, dynamic>)
          : null,
    );
  }
}

class HealthSummaryDto {
  final int feedCount;
  final double feedAmountG;
  final double attributedFeedAmountG;
  final double unallocatedFeedAmountG;
  final int toiletCount;
  final double? weightKgSnapshot;

  const HealthSummaryDto({
    this.feedCount = 0,
    this.feedAmountG = 0,
    this.attributedFeedAmountG = 0,
    this.unallocatedFeedAmountG = 0,
    this.toiletCount = 0,
    this.weightKgSnapshot,
  });

  factory HealthSummaryDto.fromJson(Map<String, dynamic> json) {
    return HealthSummaryDto(
      feedCount: _toInt(json['feedCount']),
      feedAmountG: _toDouble(json['feedAmountG']),
      attributedFeedAmountG: _toDouble(json['attributedFeedAmountG']),
      unallocatedFeedAmountG: _toDouble(json['unallocatedFeedAmountG']),
      toiletCount: _toInt(json['toiletCount']),
      weightKgSnapshot: _toNullableDouble(json['weightKgSnapshot']),
    );
  }
}

class HealthComparisonDto {
  final String baselinePeriod;
  final String compareMode;
  final double feedCountDelta;
  final double? feedCountDeltaPct;
  final double feedAmountGDelta;
  final double? feedAmountGDeltaPct;
  final double toiletCountDelta;
  final double? toiletCountDeltaPct;
  final double? weightKgDelta;
  final double? weightKgDeltaPct;

  const HealthComparisonDto({
    this.baselinePeriod = '',
    this.compareMode = 'total',
    this.feedCountDelta = 0,
    this.feedCountDeltaPct,
    this.feedAmountGDelta = 0,
    this.feedAmountGDeltaPct,
    this.toiletCountDelta = 0,
    this.toiletCountDeltaPct,
    this.weightKgDelta,
    this.weightKgDeltaPct,
  });

  String baselineLabel(S s) {
    switch (baselinePeriod) {
      case 'previous_day':
        return s.baselinePrevDay;
      case 'previous_week':
        return compareMode == 'daily_avg' ? s.baselinePrevWeekAvg : s.baselinePrevWeek;
      case 'previous_month':
        return compareMode == 'daily_avg' ? s.baselinePrevMonthAvg : s.baselinePrevMonth;
      case 'previous_year':
        return s.baselinePrevYear;
      default:
        return s.baselinePrevPeriod;
    }
  }

  factory HealthComparisonDto.fromJson(Map<String, dynamic> json) {
    return HealthComparisonDto(
      baselinePeriod: json['baselinePeriod']?.toString() ?? '',
      compareMode: json['compareMode']?.toString() ?? 'total',
      feedCountDelta: _toDouble(json['feedCountDelta']),
      feedCountDeltaPct: _toNullableDouble(json['feedCountDeltaPct']),
      feedAmountGDelta: _toDouble(json['feedAmountGDelta']),
      feedAmountGDeltaPct: _toNullableDouble(json['feedAmountGDeltaPct']),
      toiletCountDelta: _toDouble(json['toiletCountDelta']),
      toiletCountDeltaPct: _toNullableDouble(json['toiletCountDeltaPct']),
      weightKgDelta: _toNullableDouble(json['weightKgDelta']),
      weightKgDeltaPct: _toNullableDouble(json['weightKgDeltaPct']),
    );
  }
}

class HealthSeriesItemDto {
  final String bucket;
  final String bucketLabel;
  final int feedCount;
  final double feedAmountG;
  final double attributedFeedAmountG;
  final double unallocatedFeedAmountG;
  final int toiletCount;
  final double? weightKgSnapshot;

  const HealthSeriesItemDto({
    required this.bucket,
    required this.bucketLabel,
    this.feedCount = 0,
    this.feedAmountG = 0,
    this.attributedFeedAmountG = 0,
    this.unallocatedFeedAmountG = 0,
    this.toiletCount = 0,
    this.weightKgSnapshot,
  });

  factory HealthSeriesItemDto.fromJson(Map<String, dynamic> json) {
    return HealthSeriesItemDto(
      bucket: json['bucket']?.toString() ?? '',
      bucketLabel: json['bucketLabel']?.toString() ?? '',
      feedCount: _toInt(json['feedCount']),
      feedAmountG: _toDouble(json['feedAmountG']),
      attributedFeedAmountG: _toDouble(json['attributedFeedAmountG']),
      unallocatedFeedAmountG: _toDouble(json['unallocatedFeedAmountG']),
      toiletCount: _toInt(json['toiletCount']),
      weightKgSnapshot: _toNullableDouble(json['weightKgSnapshot']),
    );
  }
}

class HealthHourlyItemDto {
  final String hour;
  final int feedCount;
  final double feedAmountG;
  final int toiletCount;

  const HealthHourlyItemDto({required this.hour, this.feedCount = 0, this.feedAmountG = 0, this.toiletCount = 0});

  factory HealthHourlyItemDto.fromJson(Map<String, dynamic> json) {
    return HealthHourlyItemDto(
      hour: json['hour']?.toString() ?? '',
      feedCount: _toInt(json['feedCount']),
      feedAmountG: _toDouble(json['feedAmountG']),
      toiletCount: _toInt(json['toiletCount']),
    );
  }
}

class HealthDataCoverageDto {
  final bool hourlyOnlyForToday;
  final String? dailyAvailableFrom;
  final String? dailyAvailableTo;

  const HealthDataCoverageDto({this.hourlyOnlyForToday = true, this.dailyAvailableFrom, this.dailyAvailableTo});

  factory HealthDataCoverageDto.fromJson(Map<String, dynamic> json) {
    return HealthDataCoverageDto(
      hourlyOnlyForToday: json['hourlyOnlyForToday'] != false,
      dailyAvailableFrom: json['dailyAvailableFrom']?.toString(),
      dailyAvailableTo: json['dailyAvailableTo']?.toString(),
    );
  }
}
