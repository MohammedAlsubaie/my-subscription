import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';
import 'strings.dart';

/// Has this user already seen the quick guide?
Future<bool> onboardingSeen(String userId) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_$userId') ?? false;
}

Future<void> markOnboardingSeen(String userId) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('onboarding_$userId', true);
}

/// A short guide that circles the real buttons one by one.
/// [keys] are the keys of: add button, settings button, help button.
Future<void> showOnboarding(BuildContext context, List<GlobalKey> keys) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, __, ___) => _Tour(keys: keys),
    transitionBuilder: (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child),
  );
}

class _Tour extends StatefulWidget {
  final List<GlobalKey> keys;
  const _Tour({required this.keys});

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  int _step = 0;

  Rect? _targetRect() {
    final ctx = widget.keys[_step].currentContext;
    final box = ctx?.findRenderObject();
    if (box is! RenderBox || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final size = MediaQuery.of(context).size;
    final rect = _targetRect();
    final last = _step == widget.keys.length - 1;
    final center = rect?.center ?? Offset(size.width / 2, size.height / 2);
    final radius = rect == null
        ? 0.0
        : (rect.shortestSide > rect.longestSide ? rect.shortestSide : rect.longestSide) / 2 + 12;
    final targetInBottom = center.dy > size.height / 2;

    final card = Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('guide${_step + 1}Title'),
              style: TextStyle(
                color: p.text,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('guide${_step + 1}Body'),
              style: TextStyle(color: p.subtext, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '${_step + 1} / ${widget.keys.length}',
                  style: TextStyle(color: p.subtext, fontSize: 13),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.tr('guideSkip'),
                      style: TextStyle(color: p.subtext)),
                ),
                FilledButton(
                  onPressed: () {
                    if (last) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() => _step++);
                    }
                  },
                  child: Text(context.tr(last ? 'guideStart' : 'guideNext')),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _SpotlightPainter(
                center: rect == null ? null : center,
                radius: radius,
                ring: p.accent,
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          top: targetInBottom ? null : center.dy + radius + 20,
          bottom: targetInBottom ? size.height - center.dy + radius + 20 : null,
          child: card,
        ),
      ],
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Offset? center;
  final double radius;
  final Color ring;

  _SpotlightPainter({
    required this.center,
    required this.radius,
    required this.ring,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final overlay = Paint()..color = Colors.black.withAlpha(190);
    if (center == null) {
      canvas.drawPath(full, overlay);
      return;
    }
    final hole = Path()..addOval(Rect.fromCircle(center: center!, radius: radius));
    canvas.drawPath(Path.combine(PathOperation.difference, full, hole), overlay);
    canvas.drawCircle(
      center!,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) =>
      old.center != center || old.radius != radius;
}
