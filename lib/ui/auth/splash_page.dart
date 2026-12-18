import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/plan_repository.dart';
import 'auth_view_model.dart';
import 'pinangmate_splash.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _animDone = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _preload();
    });
  }

  void _preload() {
    try {
      unawaited(
        context
            .read<ItemRepository>()
            .watchByKategoriMeta(Kategori.wisata)
            .first
            .then<void>((_) {}, onError: (_) {}),
      );
      unawaited(
        context
            .read<PlanRepository>()
            .ambilSemuaAktif()
            .then<void>((_) {}, onError: (_) {}),
      );
    } catch (_) {
      // Provider belum tersedia: lewati preload.
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (_animDone && auth.ready && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/');
      });
    }
    return PinangMateSplash(
      onDone: () => setState(() => _animDone = true),
    );
  }
}