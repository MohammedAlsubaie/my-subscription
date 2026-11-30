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

/// A short 3-step guide for new users.
Future<void> showOnboarding(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _OnboardingDialog(),
  );
}

class _OnboardingDialog extends StatefulWidget {
  const _OnboardingDialog();

  @override
  State<_OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<_OnboardingDialog> {
  final _controller = PageController();
  int _page = 0;

  static const _icons = [
    Icons.add_circle_rounded,
    Icons.event_repeat_rounded,
    Icons.tune_rounded,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final last = _page == 2;
    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 230,
              child: PageView.builder(
                controller: _controller,
                itemCount: 3,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: p.gradient),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_icons[i], color: Colors.white, size: 36),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      context.tr('guide${i + 1}Title'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('guide${i + 1}Body'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: p.subtext, fontSize: 15, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page ? p.accent : p.subtext.withAlpha(90),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.tr('guideSkip'),
                      style: TextStyle(color: p.subtext)),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    if (last) {
                      Navigator.of(context).pop();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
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
  }
}
