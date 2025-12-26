import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/models/transactionmodel.dart';

class ChartDataPoint {
  final DateTime date;
  final double value;
  final String formattedDate;

  ChartDataPoint({
    required this.date,
    required this.value,
  }) : formattedDate = DateFormat('MMM dd, yyyy').format(date);
}

class TrackEarningsController extends GetxController {
  final selectedTab = 0.obs;
  RxList<TransactionDetail> recentTransactionList = <TransactionDetail>[].obs;
  int selectedTransactionIndex = -1;
  
  final List<ChartDataPoint> chartData = [
    ChartDataPoint(date: DateTime(2025, 1, 1), value: 50),
    ChartDataPoint(date: DateTime(2025, 2, 1), value: 100),
    ChartDataPoint(date: DateTime(2025, 3, 1), value: 250),
    ChartDataPoint(date: DateTime(2025, 4, 1), value: 250),
    ChartDataPoint(date: DateTime(2025, 5, 1), value: 250),
    ChartDataPoint(date: DateTime(2025, 6, 1), value: 150),
    ChartDataPoint(date: DateTime(2025, 7, 1), value: 200),
    ChartDataPoint(date: DateTime(2025, 8, 1), value: 400),
    ChartDataPoint(date: DateTime(2025, 9, 1), value: 500),
    ChartDataPoint(date: DateTime(2025, 10, 1), value: 750),
    ChartDataPoint(date: DateTime(2025, 11, 1), value: 900),
    ChartDataPoint(date: DateTime(2025, 12, 1), value: 1000),
  ];

  List<FlSpot> getChartData() {
    return chartData.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.value);
    }).toList();
  }

  String getTooltipDate(int index) {
    if (index >= 0 && index < chartData.length) {
      return chartData[index].formattedDate;
    }
    return '';
  }

  double getMinY() => chartData.map((e) => e.value).reduce((a, b) => a < b ? a : b);
  double getMaxY() => chartData.map((e) => e.value).reduce((a, b) => a > b ? a : b);

  void setSelectedTransactionIndex(int index) {
    selectedTransactionIndex = index;
  }
  
}