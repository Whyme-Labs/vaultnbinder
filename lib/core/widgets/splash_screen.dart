import 'package:flutter/material.dart';

/// Splash screen shown during app initialization.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? theme.colorScheme.surface
          : theme.colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: isDark
                    ? theme.colorScheme.primary
                    : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.lock,
                size: 48,
                color: isDark
                    ? Colors.white
                    : theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 32),
            // App name
            Text(
              'VaultNBinder',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: isDark ? Colors.white : Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your Private Vault',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isDark
                    ? Colors.white70
                    : Colors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 48),
            // Loading indicator
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? theme.colorScheme.primary : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
