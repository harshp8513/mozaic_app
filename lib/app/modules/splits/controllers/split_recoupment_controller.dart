import 'package:get/get.dart';

class SplitRecoupmentController extends GetxController {
  final totalRecoupment = "28,073.05".obs;
  final amountRemaining = "2,011.09".obs;
  
  final recoupmentList = <Map<String, dynamic>>[
    {
      'name': 'Jon Doe (You)',
      'role': 'Vocals',
      'imageUrl': 'assets/images/profile1.png',
      'totalAmount': 800,
      'amountRecouped': 500,
      'remaining': 300,
      'progress': 0.7,
      'takePercentage': 25,
      'description':'Recoupment of \$800 at a take of 25% until paid back.',
    },
    {
      'name': 'Mary Jane',
      'role': 'Vocals',
      'imageUrl': 'assets/images/profile2.png',
      'totalAmount': 800,
      'amountRecouped': 500,
      'remaining': 300,
      'progress': 0.5,
      'takePercentage': 25,
      'description':'Recoupment of \$800 at a take of 25% until paid back.',
    },
  ].obs;
}