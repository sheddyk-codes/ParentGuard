import 'package:flutter/material.dart';

import '../child/child_home_screen.dart';
import '../child/child_pairing_screen.dart';
import '../parent/parent_sign_in_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Prototype-only entry screen. In production the parent app and the child
/// companion app ship separately (two entry points); here one codebase holds
/// both so the whole flow can be demoed on one device.
class LauncherScreen extends StatelessWidget {
  const LauncherScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBody(
        children: [
          const SizedBox(height: 32),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.blue, AppColors.teal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ParentGuard',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Monitor • Protect • Support',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Supervision your child can see, too 💙',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 28),
          const AppCard(
            color: AppColors.blueTint,
            borderColor: AppColors.blueTint,
            child: Text(
              'Prototype launcher. One Flutter codebase holds both the parent '
              'app and the child companion app so you can try the whole flow '
              'on a single device. All data is mock data for now.',
              style: TextStyle(height: 1.35),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            icon: Icons.family_restroom,
            label: 'Parent app',
            onPressed: () => _open(context, const ParentSignInScreen()),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            icon: Icons.child_care,
            label: 'Child app — first-time setup',
            onPressed: () => _open(context, const ChildPairingScreen()),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            icon: Icons.verified_user_outlined,
            label: 'Child app — already paired',
            onPressed: () => _open(context, const ChildHomeScreen()),
          ),
        ],
      ),
    );
  }
}
