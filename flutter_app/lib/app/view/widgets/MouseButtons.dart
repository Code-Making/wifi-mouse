import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wifi_mouse/app/controllers/touchpad_controller.dart';

class Mousebuttons extends StatelessWidget {
  const Mousebuttons({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TouchpadController>();
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(40),
               border: Border.all(color: Colors.grey[800]!, width: 1)
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildButton(Icons.mouse, "Left", ()=> controller.sendClick("left")),
                  const SizedBox(width: 48,),
                  // _buildButton(Icons.circle, "Middle", ()=> controller.sendClick("middle")),
                  const SizedBox(width: 48,),
                  _buildButton(Icons.mouse, "Right", ()=> controller.sendClick("right")),
                ],
              ),
            ),
          )
      ),
    );
  }

  Widget _buildButton(IconData icon, String label, VoidCallback onTap){
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ]
            ),
            child: Icon(icon, color: Colors.white70, size: 28,),
          ),
          const SizedBox(height: 8,),
          Text(
            label, style: const TextStyle(color: Colors.white70,fontSize: 13),
          )
        ],
      ),
    );
  }
}
