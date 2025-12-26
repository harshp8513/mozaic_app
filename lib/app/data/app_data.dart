import 'package:intl/intl.dart';

class ChartData {
  ChartData({
    this.date,
    this.close = 0.0,
  });

  final DateTime? date;
  final double close;
}

List<ChartData> monthGraphData = [
  ChartData(
    date: DateTime.parse('2024-05-01T00:00:00.000Z'),
    close: 90,
  ),
  ChartData(
    date: DateTime.parse('2024-05-02T00:00:00.000Z'),
    close: 100,
  ),
  ChartData(
    date: DateTime.parse('2024-05-03T00:00:00.000Z'),
    close: 120,
  ),
  ChartData(
    date: DateTime.parse('2024-05-04T00:00:00.000Z'),
    close: 110,
  ),
  ChartData(
    date: DateTime.parse('2024-05-05T00:00:00.000Z'),
    close: 130,
  ),
  ChartData(
    date: DateTime.parse('2024-05-06T00:00:00.000Z'),
    close: 140,
  ),
  ChartData(
    date: DateTime.parse('2024-05-07T00:00:00.000Z'),
    close: 160,
  ),
  ChartData(
    date: DateTime.parse('2024-05-08T00:00:00.000Z'),
    close: 150,
  ),
  ChartData(
    date: DateTime.parse('2024-05-09T00:00:00.000Z'),
    close: 140,
  ),
  ChartData(
    date: DateTime.parse('2024-05-10T00:00:00.000Z'),
    close: 160,
  ),
  ChartData(
    date: DateTime.parse('2024-05-11T00:00:00.000Z'),
    close: 170,
  ),
  ChartData(
    date: DateTime.parse('2024-05-12T00:00:00.000Z'),
    close: 175,
  ),
  ChartData(
    date: DateTime.parse('2024-05-13T00:00:00.000Z'),
    close: 140,
  ),
  ChartData(
    date: DateTime.parse('2024-05-14T00:00:00.000Z'),
    close: 130,
  ),
  ChartData(
    date: DateTime.parse('2024-05-15T00:00:00.000Z'),
    close: 140,
  ),
  ChartData(
    date: DateTime.parse('2024-05-16T00:00:00.000Z'),
    close: 150,
  ),
  ChartData(
    date: DateTime.parse('2024-05-17T00:00:00.000Z'),
    close: 160,
  ),
  ChartData(
    date: DateTime.parse('2024-05-18T00:00:00.000Z'),
    close: 170,
  ),
  ChartData(
    date: DateTime.parse('2024-05-19T00:00:00.000Z'),
    close: 180,
  ),
  ChartData(
    date: DateTime.parse('2024-05-20T00:00:00.000Z'),
    close: 190,
  ),
  ChartData(
    date: DateTime.parse('2024-05-21T00:00:00.000Z'),
    close: 200,
  ),
];

List<ChartData> weekGraphData = [
  ChartData(
    date: DateTime.parse('2024-05-05T00:00:00.000Z'),
    close: 90,
  ),
  ChartData(
    date: DateTime.parse('2024-05-06T00:00:00.000Z'),
    close: 100,
  ),
  ChartData(
    date: DateTime.parse('2024-05-07T00:00:00.000Z'),
    close: 130,
  ),
  ChartData(
    date: DateTime.parse('2024-05-08T00:00:00.000Z'),
    close: 120,
  ),
  ChartData(
    date: DateTime.parse('2024-05-09T00:00:00.000Z'),
    close: 140,
  ),
  ChartData(
    date: DateTime.parse('2024-05-10T00:00:00.000Z'),
    close: 180,
  ),
  ChartData(
    date: DateTime.parse('2024-05-11T00:00:00.000Z'),
    close: 200,
  ),
];

List<ChartData> dayGraphData = [
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T02:15:00.000Z', true),
    close: 90,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T04:32:00.000Z', true),
    close: 100,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T06:45:00.000Z', true),
    close: 110,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T08:21:00.000Z', true),
    close: 120,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T10:10:00.000Z', true),
    close: 110,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T12:05:00.000Z', true),
    close: 130,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T14:50:00.000Z', true),
    close: 140,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T16:28:00.000Z', true),
    close: 150,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T18:40:00.000Z', true),
    close: 170,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T20:55:00.000Z', true),
    close: 190,
  ),
  ChartData(
    date: DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
        .parse('2024-05-03T22:38:00.000Z', true),
    close: 200,
  ),
];
