/// Supported analytics reporting timeframes.
enum AnalyticsTimeRange {
  today,
  thisWeek,
  thisMonth,
  last30Days,
  allTime,
}

extension AnalyticsTimeRangeExtension on AnalyticsTimeRange {
  String get label {
    switch (this) {
      case AnalyticsTimeRange.today:
        return 'Today';
      case AnalyticsTimeRange.thisWeek:
        return 'This Week';
      case AnalyticsTimeRange.thisMonth:
        return 'This Month';
      case AnalyticsTimeRange.last30Days:
        return 'Last 30 Days';
      case AnalyticsTimeRange.allTime:
        return 'All Time';
    }
  }
}
