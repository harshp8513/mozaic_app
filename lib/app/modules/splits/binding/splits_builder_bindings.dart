import 'package:get/get.dart';
import 'package:mozaic/app/modules/splits/controllers/splits_builder_controller.dart';

class SplitsBuilderBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplitBuilderController>(() => SplitBuilderController());
  }
}
