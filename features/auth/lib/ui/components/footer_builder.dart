import 'package:auth/constants/index.dart';
import 'package:core/logger/logger.dart';
import 'package:design_system/design_system.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

enum FooterType { signIn, register }

Widget footerBuilder(
  BuildContext context,
  AuthAction action,
  FooterType type,
  Logger logger,
) {
  switch (type) {
    case FooterType.signIn:
      return _AuthFooter(
        title: strings.auth.dont_have_account,
        linkText: strings.auth.register,
        onTap: () {
          logger.d('Navigating to register screen');

          // Swap the page, keeping whatever opened sign-in underneath.
          context.pushReplacement(AuthRoutes.signUp);
        },
      );
    case FooterType.register:
      return _AuthFooter(
        title: strings.auth.already_have_account,
        linkText: strings.auth.sign_in,
        onTap: () {
          logger.d('Navigating to sign in screen');

          context.pushReplacement(AuthRoutes.signIn);
        },
      );
  }
}

class _AuthFooter extends StatelessWidget {
  final String title;
  final String linkText;
  final VoidCallback onTap;

  const _AuthFooter({
    required this.title,
    required this.linkText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title),
          AppButton.text(label: linkText, onPressed: onTap),
        ],
      ),
    );
  }
}
