import 'package:flutter/material.dart';

import '../app/theme.dart';

class CyberHudQuestionPanel extends StatelessWidget {
  const CyberHudQuestionPanel({
    required this.label,
    required this.child,
    super.key,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _HudPanelPainter(),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 170),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(27, 26, 27, 38),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppTheme.secondary,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                ...List.generate(
                  3,
                  (i) => Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 4),
                    color: i == 0
                        ? AppTheme.accent
                        : AppTheme.secondary.withValues(alpha: .35),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            child,
          ],
        ),
      ),
    ),
  );
}

class CyberHudOptionButton extends StatelessWidget {
  const CyberHudOptionButton({
    required this.letter,
    required this.label,
    required this.accent,
    required this.selected,
    required this.onPressed,
    this.enabled = true,
    super.key,
  });

  final String letter;
  final String label;
  final Color accent;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: selected ? .97 : 1,
    duration: const Duration(milliseconds: 160),
    child: CustomPaint(
      painter: _HudOptionPainter(accent: accent, active: selected),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
          alignment: Alignment.centerLeft,
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFFE7EDFA),
          disabledForegroundColor: const Color(0xFFE7EDFA),
          side: BorderSide.none,
          shape: const RoundedRectangleBorder(),
        ),
        onPressed: enabled ? onPressed : null,
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: .13),
                border: Border.all(color: accent.withValues(alpha: .75)),
              ),
              child: Text(
                letter,
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HudPanelPainter extends CustomPainter {
  const _HudPanelPainter();

  Path _path(Size size) => Path()
    ..moveTo(22, 3)
    ..lineTo(size.width * .28, 3)
    ..lineTo(size.width * .33, 10)
    ..lineTo(size.width * .67, 10)
    ..lineTo(size.width * .72, 3)
    ..lineTo(size.width - 25, 3)
    ..lineTo(size.width - 4, 23)
    ..lineTo(size.width - 4, size.height - 32)
    ..lineTo(size.width - 20, size.height - 15)
    ..lineTo(size.width * .68, size.height - 15)
    ..lineTo(size.width * .63, size.height - 4)
    ..lineTo(size.width * .37, size.height - 4)
    ..lineTo(size.width * .32, size.height - 15)
    ..lineTo(20, size.height - 15)
    ..lineTo(4, size.height - 32)
    ..lineTo(4, 23)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);
    final rect = Offset.zero & size;
    canvas.drawShadow(
      path,
      AppTheme.secondary.withValues(alpha: .35),
      16,
      true,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10195B), Color(0xFF07192D), Color(0xFF06324A)],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0xFF4435D2).withValues(alpha: .88),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = const LinearGradient(
          colors: [Color(0xFF5740FF), AppTheme.secondary],
        ).createShader(rect),
    );
    final cyan = Paint()
      ..color = AppTheme.secondary
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width * .34, 8),
      Offset(size.width * .43, 8),
      cyan,
    );
    canvas.drawLine(
      Offset(size.width * .67, 8),
      Offset(size.width * .76, 8),
      cyan,
    );
    final detail = Paint()..color = AppTheme.secondary.withValues(alpha: .5);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(23 + (i * 10), size.height - 28, 6, 6),
        detail,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HudOptionPainter extends CustomPainter {
  const _HudOptionPainter({required this.accent, required this.active});

  final Color accent;
  final bool active;

  Path _path(Size size) => Path()
    ..moveTo(14, 3)
    ..lineTo(size.width * .35, 3)
    ..lineTo(size.width * .41, 9)
    ..lineTo(size.width * .69, 9)
    ..lineTo(size.width * .75, 3)
    ..lineTo(size.width - 15, 3)
    ..lineTo(size.width - 3, 15)
    ..lineTo(size.width - 3, size.height - 15)
    ..lineTo(size.width - 15, size.height - 3)
    ..lineTo(14, size.height - 3)
    ..lineTo(3, size.height - 14)
    ..lineTo(3, 14)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);
    final rect = Offset.zero & size;
    if (active) {
      canvas.drawShadow(path, accent.withValues(alpha: .55), 11, true);
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF15124B),
            active ? accent.withValues(alpha: .2) : const Color(0xFF06324A),
          ],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 3 : 2
        ..shader = LinearGradient(
          colors: [const Color(0xFF5540DC), accent],
        ).createShader(rect),
    );
    final notch = Paint()
      ..color = accent
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(size.width * .41, 8),
      Offset(size.width * .52, 8),
      notch,
    );
    final detail = Paint()..color = accent.withValues(alpha: .45);
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - 35 + (i * 7), size.height - 13, 4, 4),
        detail,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HudOptionPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.active != active;
}
