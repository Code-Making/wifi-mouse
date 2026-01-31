import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wifi_mouse/app/controllers/touchpad_controller.dart';
import 'package:wifi_mouse/app/view/widgets/MouseButtons.dart';
import 'package:wifi_mouse/app/view/widgets/finger_cursor.dart';
import 'package:wifi_mouse/app/view/widgets/scroll_sensitivity_slider.dart';
import 'package:wifi_mouse/app/view/widgets/status_indicator.dart';

class TouchpadScreen extends StatelessWidget {
  const TouchpadScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final controller = Get.find<TouchpadController>();
    return Scaffold(
      body: Stack(
        children: [
          //Full Screen gesture area
          GestureDetector(
            behavior: HitTestBehavior.opaque,

            onDoubleTap: () => controller.sendClick("left"),

            onLongPressStart: (details) {
              controller.isDragging.value = true;
              controller.sendMouseDown();
              HapticFeedback.heavyImpact();
              controller.currentFingerPosition.value = details.localPosition;
            },

            onLongPressMoveUpdate: (details){
              if(controller.isDragging.value && controller.lastPosition != null){
                final dx = details.localPosition.dx - controller.lastPosition!.dx;
                final dy = details.localPosition.dy - controller.lastPosition!.dy;
                controller.sendDelta(dx, dy);
              }
              controller.setLastPosition = details.localPosition;
              controller.currentFingerPosition.value = details.localPosition;
            },

            onLongPressEnd: (_){
              controller.isDragging.value = false;
              controller.sendMouseUP();
              controller.currentFingerPosition.value = null;
              controller.setLastPosition = null;
            },

            onScaleStart: (details){
             controller.setLastPosition = details.localFocalPoint;
             controller.currentFingerPosition.value =
             (details.pointerCount == 1) ? details.localFocalPoint : null;
            },

            onScaleUpdate: (details){
              controller.currentFingerPosition.value = (details.pointerCount == 1 && !controller.isDragging.value)
                  ? details.localFocalPoint
                  : null;

              if(details.pointerCount >=2){
                final delta = details.focalPointDelta;
                final scrollX = delta.dx.round();
                final scrollY = delta.dy.round(); //natural scroll

                if(scrollX !=0 || scrollY !=0){
                  controller.sendScroll(scrollX, scrollY);
                }
              }else if(details.pointerCount == 1 && !controller.isDragging.value
                && controller.lastPosition != null){
                final dx = details.localFocalPoint.dx - controller.lastPosition!.dx;
                final dy = details.localFocalPoint.dy - controller.lastPosition!.dy;

                controller.sendDelta(dx, dy);
              }

              controller.setLastPosition = details.localFocalPoint;
            },

            onScaleEnd: (_){
              if(controller.isDragging.value){
                controller.isDragging.value = false;
                controller.sendMouseUP();
              }
              controller.currentFingerPosition.value = null;
              controller.setLastPosition = null;
            },

            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF7F9FC),
                    Color(0xFFEDEFF3),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 100.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      "Touchpad",
                      style: GoogleFonts.lato(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: const Color(0xFF1F2937),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Wireless Mouse Controller",
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Gesture cards
                    _gestureCard("☝️", "Move Cursor", "Single finger move"),
                    _gestureCard("✌️", "Scroll", "Two finger swipe"),
                    _gestureCard("🖱️", "Left Click", "Double tap"),
                    _gestureCard("📐", "Drag / Select", "Long press + move"),
                  ],
                ),
              ),
            ),

          ),
          //overlays / widgets

          Obx(() => FingerCursor(position: controller.currentFingerPosition.value,)),

          const StatusIndicator(),

          const ScrollSensitivitySlider(),

          const Mousebuttons()
        ],
      ),
    );
  }
  //gesture card
  Widget _gestureCard(String icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        width: 320,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 26),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.lato(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
