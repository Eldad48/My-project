import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/providers.dart';

const _categories = [
  ('Technology', Icons.computer_outlined),
  ('Music', Icons.music_note_outlined),
  ('Sports', Icons.sports_soccer_outlined),
  ('Fashion', Icons.style_outlined),
  ('Nature', Icons.park_outlined),
  ('Food', Icons.restaurant_outlined),
  ('Travel', Icons.flight_outlined),
  ('Photography', Icons.camera_alt_outlined),
  ('Comedy', Icons.sentiment_very_satisfied_outlined),
  ('Science', Icons.science_outlined),
  ('Gaming', Icons.sports_esports_outlined),
  ('Art', Icons.palette_outlined),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final Set<String> _selected = {};
  bool _loading = false;

  Future<void> _continue() async {
    setState(() => _loading = true);
    try {
      await ref
          .read(authServiceProvider)
          .updatePreferences(_selected.toList());
    } catch (_) {}
    if (mounted) context.go('/feed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'What do you love?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pick at least 3 categories to personalise your feed.',
                style: TextStyle(color: Color(0xFF888888), fontSize: 15),
              ),
              const SizedBox(height: 32),

              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final (name, icon) = _categories[i];
                    final selected = _selected.contains(name);
                    return GestureDetector(
                      onTap: () => setState(() {
                        if (selected) {
                          _selected.remove(name);
                        } else {
                          _selected.add(name);
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF111111),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF6C63FF)
                                : const Color(0xFF222222),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon,
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF666666),
                                size: 28),
                            const SizedBox(height: 8),
                            Text(
                              name,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF888888),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              Text(
                '${_selected.length} selected',
                style: const TextStyle(color: Color(0xFF666666), fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: (_selected.length >= 3 && !_loading)
                      ? _continue
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    disabledBackgroundColor: const Color(0xFF222222),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: const Color(0xFF444444),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : Text(
                          _selected.length < 3
                              ? 'Select at least ${3 - _selected.length} more'
                              : 'Start exploring',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
