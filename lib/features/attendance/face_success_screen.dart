import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/primary_button.dart';

class FaceSuccessScreen extends StatelessWidget {
  const FaceSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Icon(Icons.verified, size: 120, color: AppColors.success),
              const SizedBox(height: 24),
              Text(
                l.successTitle,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                l.successSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const Spacer(),
              PrimaryButton(
                label: l.successDone,
                icon: Icons.check,
                onPressed: () => context.go(AppRoutes.dashboard),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
