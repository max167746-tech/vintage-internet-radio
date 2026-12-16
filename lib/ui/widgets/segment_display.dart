import 'package:flutter/material.dart';

import '../theme.dart';

/// Round brass `-` / `+` button used on the walnut VOLUME panel.
class BrassButton extends StatelessWidget {
  const BrassButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: VT.brassGradient,
          border: Border.all(color: VT.brassDark, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xFF241505),
              fontFamily: VT.fontFamilyDigits,
            ),
          ),
        ),
      ),
    );
  }
}
