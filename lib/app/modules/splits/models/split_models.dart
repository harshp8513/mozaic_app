class Split {
  final String id;
  final String title;
  final String description;
  final double amount;
  final DateTime createdAt;
  final List<Collaborator> collaborators;

  Split({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.createdAt,
    required this.collaborators,
  });
}

class Collaborator {
  final String id;
  final String name;
  final String avatarUrl;
  final double contribution;

  Collaborator({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.contribution,
  });
}

class ChartData {
  final DateTime date;
  final double value;

  ChartData({
    required this.date,
    required this.value,
  });
}