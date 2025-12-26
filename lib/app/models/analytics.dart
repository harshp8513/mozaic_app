import 'package:intl/intl.dart';

class Analytics {
  List<ChartPlot> datapoints = [];

  Analytics(this.datapoints);

  Analytics.fromJson(List json) {
    json.forEach((e) {
      datapoints.add(ChartPlot.fromJson(e));
    });
  }

  double getTotalMoney(DateTime fromDate, DateTime toDate) {
    double total = 0.0;
    datapoints.forEach((d) {
      if (d.datetime.isAtSameMomentAs(fromDate) ||
          d.datetime.isAtSameMomentAs(toDate) ||
          (d.datetime.isAfter(fromDate) && d.datetime.isBefore(toDate))) {
        total += d.amount;
      }
    });
    return total;
  }
}

class ChartPlot {
  String date = '';
  double amount = 0.0;
  DateTime datetime = new DateTime.now();

  ChartPlot(this.date, this.amount);

  ChartPlot.fromJson(Map<String, dynamic> json) {
    date = json['x'];
    amount = json['y'];
    DateFormat format = DateFormat('yyyy-MM-ddTHH:mm:ssZ');
    datetime = format.parse(date, true);
  }
}
