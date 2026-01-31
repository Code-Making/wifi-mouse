import 'package:flutter/material.dart';

class FingerCursor extends StatelessWidget {
  final Offset? position;
  const FingerCursor({super.key, this.position});

  @override
  Widget build(BuildContext context) {
    if (position == null) return const SizedBox.shrink();

    return Positioned(
      left: position!.dx - 30,
      top: position!.dy - 30, // ❗ also FIXED (you had right instead of top)
      child: IgnorePointer(
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,

            // ✅ Opacity baked into color (SAFE)
            color: Colors.blue.withOpacity(0.22),

            border: Border.all(
              color: Colors.blueAccent.withOpacity(0.8),
              width: 2.5,
            ),

            // ✅ Shadows stay fully supported
            boxShadow: [
              BoxShadow(
                color: Colors.blueAccent.withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
