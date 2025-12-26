import 'package:get/get.dart';

class SplitAgreementsController extends GetxController {
  final splitAgreements = [
    {
      'imageUrl': '',  // Add default profile image
      'name': 'You',
      'role': 'Vocals',
      'percentage': 30,
      'showCrown': true,
      'showProgressBar': true,
    },
    {
      'imageUrl': '',
      'name': 'Mary',
      'role': 'Vocals',
      'percentage': 30,
      'showCrown': false,
      'showProgressBar': true,
    },
    {
      'imageUrl': '',
      'name': 'John',
      'role': 'Vocals',
      'percentage': 50,
      'showCrown': false,
      'showProgressBar': true,
    },
  ].obs;

  double getTotalPercentage() {
    return splitAgreements.fold(0.0, (sum, item) => sum + (item['percentage'] as num));
  }
}