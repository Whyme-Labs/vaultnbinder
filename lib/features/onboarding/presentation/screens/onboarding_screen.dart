import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routing/routes.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/onboarding_page.dart';

/// Onboarding screen shown to new users.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    OnboardingPageData(
      icon: Icons.lock,
      title: 'Your Private Vault',
      description:
          'Store all your important information in one secure, encrypted vault. '
          'Your data never leaves your device unencrypted.',
      color: Color(0xFF6366F1),
    ),
    OnboardingPageData(
      icon: Icons.dashboard,
      title: 'Canvas View',
      description:
          'Capture ideas quickly with cards on a freeform canvas. '
          'Organize your thoughts visually and link them to records.',
      color: Color(0xFF8B5CF6),
    ),
    OnboardingPageData(
      icon: Icons.folder_special,
      title: 'Binder View',
      description:
          'Organize structured records like assets, policies, contacts, and more. '
          'Everything is encrypted and searchable.',
      color: Color(0xFFEC4899),
    ),
    OnboardingPageData(
      icon: Icons.timeline,
      title: 'Life Log',
      description:
          'Track events and milestones over time. '
          'Create a timeline of your life that only you can see.',
      color: Color(0xFF14B8A6),
    ),
    OnboardingPageData(
      icon: Icons.smart_toy,
      title: 'Private AI Assistant',
      description:
          'Get help organizing your data with an AI that runs entirely on your device. '
          'Your information stays private.',
      color: Color(0xFFF59E0B),
    ),
    OnboardingPageData(
      icon: Icons.security,
      title: 'Zero-Knowledge Sync',
      description:
          'Sync across devices while keeping your data private. '
          'The server only sees encrypted blobs - never your actual data.',
      color: Color(0xFF10B981),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: const Text('Skip'),
                ),
              ),
            ),

            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return OnboardingPage(data: page);
                },
              ),
            ),

            // Page indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentPage == index
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Back'),
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: _currentPage == _pages.length - 1
                          ? _completeOnboarding
                          : _nextPage,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _currentPage == _pages.length - 1
                              ? 'Get Started'
                              : 'Next',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _completeOnboarding() async {
    await ref.read(onboardingCompleteProvider.notifier).markComplete();
    if (mounted) {
      context.go(Routes.setup);
    }
  }
}

/// Data for an onboarding page.
class OnboardingPageData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}
