import 'package:get/get.dart';
import 'package:wifi_mouse/app/view/touchpad_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = AppRoutes.TOUCHPAD;

  static final routes = [
    GetPage(
      name: AppRoutes.TOUCHPAD,
      page: () => TouchpadScreen(),
    ),
  ];
}
