import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../heritage/core/theme.dart' as h;
import '../heritage/shared/common.dart' as hc;
import '../heritage/shared/motifs.dart' as hm;
import 'auth_view_model.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthViewModel>().loggedIn;
    if (loggedIn) return child;

    return Container(
      color: h.AppColors.warmIvory,
      child: SafeArea(
        child: hc.EmptyStateView(
          icon: Icons.luggage_outlined,
          title: 'Simpan perjalananmu',
          subtitle: 'Masuk supaya rencana dan favoritmu tersimpan di akun.',
          actionLabel: 'Masuk / Daftar',
          onAction: () => context.push('/login'),
        ),
      ),
    );
  }
}

Future<void> showAjakanMasuk(BuildContext context, {VoidCallback? onLater}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: h.AppColors.warmIvory,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const hm.PinangMateCrest(size: 64, animated: true),
          const SizedBox(height: 12),
          Text(
            'Simpan perjalananmu',
            style: h.AppTheme.serif(
              size: 18,
              color: h.AppColors.darkGreen,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Masuk supaya rencana dan favoritmu tersimpan di akun.',
            textAlign: TextAlign.center,
            style: h.AppTheme.sans(
              size: 12.5,
              color: h.AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: hc.EmeraldButton(
              label: 'Masuk / Daftar',
              icon: Icons.login_rounded,
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/login');
              },
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onLater?.call();
            },
            style: TextButton.styleFrom(
              foregroundColor: h.AppColors.emerald,
            ),
            child: Text(
              'Nanti saja',
              style: h.AppTheme.sans(
                size: 13,
                weight: FontWeight.w600,
                color: h.AppColors.emerald,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}