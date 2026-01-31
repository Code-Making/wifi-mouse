

import 'package:get/get.dart';
import 'package:wifi_mouse/app/controllers/touchpad_controller.dart';

class InitialBinding extends Bindings{
  @override
  void dependencies(){
    Get.lazyPut<TouchpadController>(
        ()=> TouchpadController(),
    );
  }
}