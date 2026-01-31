import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/touchpad_controller.dart';

class ScrollSensitivitySlider extends StatelessWidget {
  const ScrollSensitivitySlider({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TouchpadController>();

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 120, left: 24, right: 24),
          child: Obx(
                () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Icon(Icons.remove_circle_outline, color: Colors.black, size: 20),
                    Text(
                      "Scroll Speed",
                      style: TextStyle(color: Colors.black, fontSize: 14),
                    ),
                    Icon(Icons.add_circle_outline, color: Colors.black, size: 20),
                  ],
                ),
                Slider(
                  value: controller.scrollSesitivity.value,
                  min: 0.5,
                  max: 3.0,
                  divisions: 25,
                  label: controller.scrollSesitivity.value.toStringAsFixed(1),
                  activeColor: Colors.blueAccent,
                  inactiveColor: Colors.grey[800],
                  onChanged: (value) {
                    controller.scrollSesitivity.value = value;
                  },
                ),
                Text(
                  "${controller.scrollSesitivity.value.toStringAsFixed(1)}×",
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}