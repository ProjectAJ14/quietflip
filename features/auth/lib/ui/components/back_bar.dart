import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// Puts a Back button above an auth screen when there is a page to go back
/// to (sign-in opened from Settings). FirebaseUI's screens have no app bar,
/// so without it a pushed sign-in page could only be left by a swipe or the
/// system back.
class AuthBackBar extends StatelessWidget {
  const AuthBackBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.canPop()) return child;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton.text(
                onPressed: () => context.pop(),
                icon: Icons.chevron_left_rounded,
                label: strings.generic.back,
              ),
            ),
          ),
          // The Back row already sits below the status bar and notch.
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
