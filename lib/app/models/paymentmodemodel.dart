class PaymentMethod {
  String? title;
  String? subtitle;
  String? image;
  bool? comingSoon;

  PaymentMethod({this.title, this.subtitle, this.image, this.comingSoon});

  PaymentMethod.fromJson(Map<String, dynamic> json) {
    title = json['title'] ?? '';
    subtitle = json['subtitle'] ?? '';
    image = json['image'] ?? '';
    comingSoon = json['comingSoon'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['subtitle'] = subtitle;
    data['image'] = image;
    return data;
  }
}
