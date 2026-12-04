import 'package:flutter/material.dart';
import 'package:tokigo/core/theme/tokigo_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_failure_message.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../../core/auth/auth_state.dart';
import '../../../../core/auth/google_auth_config.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/app_button.dart';
import '../../../../core/widgets/ai_entrance_animation.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../l10n/app_localizations.dart';

/// Google sign-in page (Phase 17).
///
/// On success the router-level listener on [authUserProvider] sends the user
/// to their profile. Email/password authentication is not exposed here yet.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();

  /// Which control was used last, so a failure is described accurately.
  AuthAction _lastAction = AuthAction.password;

  Future<void> _signInWithGoogle() async {
    setState(() => _lastAction = AuthAction.google);
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    if (ref.read(authControllerProvider) is AuthAuthenticated) {
      context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;
    final l10n = AppLocalizations.of(context)!;

    // Surface a safe error message; never raw exception text.
    final errorMessage = switch (authState) {
      AuthError(:final error) => authFailureMessage(error, action: _lastAction),
      _ => null,
    };

    return Scaffold(
      backgroundColor: context.tokigoColors.background,
      body: SafeArea(
        // `bottom: false` left the form's last field under the Android
        // navigation bar (the pill it was written for is gone).
        child: AiEntranceAnimation(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Entered with `go('/auth')` from Profile: with no history to pop,
              // the control lands back on that surface.
              AppPageHeader(
                subtitle: l10n.authSubtitle,
                backFallbackLocation: '/profile',
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (GoogleAuthConfig.isConfigured) ...[
                              Align(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 300,
                                  ),
                                  child: AppButton(
                                    label: l10n.continueWithGoogle,
                                    leadingIcon: Icons.g_mobiledata,
                                    onPressed: isLoading
                                        ? null
                                        : _signInWithGoogle,
                                  ),
                                ),
                              ),
                            ] else ...[
                              Text(
                                l10n.googleSignInNotConfigured,
                                textAlign: TextAlign.center,
                              ),
                            ],
                            if (errorMessage != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                errorMessage,
                                style: TextStyle(
                                  color: context.tokigoColors.danger,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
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
