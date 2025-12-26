class ChartDataPoint {
  final DateTime date;
  final double value;

  ChartDataPoint({required this.date, required this.value});
}

class ChartData {
  final List<ChartDataPoint> dataPoints;
  final double minValue;
  final double maxValue;

  ChartData({required this.dataPoints, required this.minValue, required this.maxValue});

  static ChartData sampleData() {
    return ChartData(
      dataPoints: [
        ChartDataPoint(date: DateTime(2025, 1, 1), value: 50),
        ChartDataPoint(date: DateTime(2025, 2, 1), value: 100),
        ChartDataPoint(date: DateTime(2025, 3, 1), value: 250),
        ChartDataPoint(date: DateTime(2025, 4, 1), value: 250),
        ChartDataPoint(date: DateTime(2025, 5, 1), value: 250),
        ChartDataPoint(date: DateTime(2025, 6, 1), value: 180),
        ChartDataPoint(date: DateTime(2025, 7, 1), value: 200),
        ChartDataPoint(date: DateTime(2025, 8, 1), value: 400),
        ChartDataPoint(date: DateTime(2025, 9, 1), value: 500),
        ChartDataPoint(date: DateTime(2025, 10, 1), value: 750),
        ChartDataPoint(date: DateTime(2025, 11, 1), value: 900),
        ChartDataPoint(date: DateTime(2025, 12, 1), value: 1000),
      ],
      minValue: 50,
      maxValue: 1000,
    );
  }
}