
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wifi_mouse/app/controllers/touchpad_controller.dart';

class StatusIndicator extends StatelessWidget {
  const StatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TouchpadController>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(
            ()=> Container(
              decoration: BoxDecoration(
                  border: Border.all(
                      color: Colors.grey
                  ),
                borderRadius: BorderRadius.circular(8)
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: controller.statusColor.value,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: controller.statusColor.value.withValues(alpha: 0.6),
                            blurRadius: 8
                          )
                        ]
                      ),
                    ),
                    const SizedBox(width: 10,),
                    Expanded(
                      child: Text(
                        controller.statusText.value,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          color: controller.statusColor.value.withValues(alpha: 1),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
        ),
      ),
    );
  }
}
