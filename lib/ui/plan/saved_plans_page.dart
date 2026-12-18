import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/models/plan_codec.dart';
import '../../data/repositories/plan_repository.dart';
import '../auth/auth_view_model.dart';
import '../category/category_list_page.dart' show judulKategori;
import '../core/load_status.dart';
import '../core/state_views.dart';
import '../heritage/core/theme.dart' as h;
import '../heritage/shared/animations.dart' as ha;
import '../heritage/shared/common.dart' as hc;

import 'plan_format.dart';
import 'plan_result_page.dart' show PlanBody;
import 'saved_plans_view_model.dart';

Future<bool> _konfirmasiHapus(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus rencana?'),
      content: const Text('Rencana ini akan dihapus permanen.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return ok == true;
}

String _judul(SavedPlan s) {
  final h = s.plan.hari;
  if (h.isEmpty) return 'Rencana liburan';
  return rentangTanggal(h.first.tanggal, h.last.tanggal);
}

class SavedPlansPage extends StatelessWidget {
  const SavedPlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) {
      return Scaffold(
        backgroundColor: h.AppColors.warmIvory,
        appBar: AppBar(
          backgroundColor: h.AppColors.warmIvory,
          foregroundColor: h.AppColors.darkGreen,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Rencana tersimpan',
            style: h.AppTheme.serif(
              size: 20,
              color: h.AppColors.darkGreen,
            ),
          ),
        ),
        body: const hc.EmptyStateView(
          icon: Icons.bookmarks_outlined,
          title: 'Belum masuk',
          subtitle: 'Masuk dulu untuk melihat rencanamu.',
        ),
      );
    }
    return ChangeNotifierProvider(
      create: (c) => SavedPlansViewModel(c.read<PlanRepository>(), uid),
      child: Scaffold(
        backgroundColor: h.AppColors.warmIvory,
        appBar: AppBar(
          backgroundColor: h.AppColors.warmIvory,
          foregroundColor: h.AppColors.darkGreen,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Rencana tersimpan',
            style: h.AppTheme.serif(
              size: 20,
              color: h.AppColors.darkGreen,
            ),
          ),
        ),
        body: const _ListBody(),
      ),
    );
  }
}

class _ListBody extends StatelessWidget {
  const _ListBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SavedPlansViewModel>();
    return switch (vm.status) {
      LoadStatus.loading => const LoadingView(),
      LoadStatus.error => ErrorView(
          message: 'Gagal memuat rencana. Periksa koneksi lalu coba lagi.',
          onRetry: vm.retry,
        ),
      LoadStatus.empty => hc.EmptyStateView(
          icon: Icons.bookmarks_outlined,
          title: 'Belum ada rencana tersimpan',
          subtitle: 'Susun rencana pertamamu lewat form.',
          actionLabel: 'Susun Rencana',
          onAction: () => context.go('/rencana'),
        ),
      LoadStatus.ready => ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          itemCount: vm.items.length,
          separatorBuilder: (context, i) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final s = vm.items[i];
            final jenis =
                s.plan.input.kategori.map(judulKategori).join(', ');
            return ha.FadeSlideIn(
              delay: ha.staggerDelay(i, stepMs: 60, maxSteps: 6),
              child: hc.HeritageCard(
                padding: const EdgeInsets.all(14),
                onTap: () =>
                    context.push('/rencana/tersimpan/${s.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: h.AppColors.softEmerald,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.luggage_outlined,
                            color: h.AppColors.emerald,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _judul(s),
                                style: h.AppTheme.serif(
                                  size: 17,
                                  color: h.AppColors.darkGreen,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${s.plan.hari.length} hari · ${rupiah(s.plan.total)}',
                                style: h.AppTheme.sans(
                                  size: 12,
                                  weight: FontWeight.w700,
                                  color: h.AppColors.emerald,
                                ),
                              ),
                              if (jenis.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  jenis,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: h.AppTheme.sans(
                                    size: 11.5,
                                    color: h.AppColors.muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: h.AppColors.danger,
                          ),
                          onPressed: () async {
                            final messenger =
                                ScaffoldMessenger.of(context);
                            if (!await _konfirmasiHapus(context)) return;
                            final ok = await vm.hapus(s.id);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Rencana dihapus.'
                                      : 'Gagal menghapus rencana.',
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    };
  }
}

class SavedPlanPage extends StatefulWidget {
  const SavedPlanPage({super.key, required this.id});

  final String id;

  @override
  State<SavedPlanPage> createState() => _SavedPlanPageState();
}

class _SavedPlanPageState extends State<SavedPlanPage> {
  late Future<SavedPlan?> _future;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _uid = context.read<AuthViewModel>().user?.uid;
    _muat();
  }

  void _muat() {
    final uid = _uid;
    _future = uid == null
        ? Future<SavedPlan?>.value(null)
        : context.read<PlanRepository>().ambil(uid, widget.id);
  }

  Future<void> _hapus() async {
    final uid = _uid;
    if (uid == null) return;
    final repo = context.read<PlanRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (!await _konfirmasiHapus(context)) return;
    try {
      await repo.hapus(uid, widget.id).timeout(const Duration(seconds: 8));
    } on TimeoutException {
      // Offline: dihapus saat online.
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menghapus rencana.')),
      );
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Rencana dihapus.')));
    router.pop();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SavedPlan?>(
      future: _future,
      builder: (context, snap) {
        final saved = snap.data;
        final Widget body;
        if (snap.connectionState != ConnectionState.done) {
          body = const LoadingView();
        } else if (snap.hasError) {
          body = ErrorView(
            message: 'Gagal memuat rencana. Periksa koneksi lalu coba lagi.',
            onRetry: () => setState(_muat),
          );
        } else if (saved == null) {
          body = const hc.EmptyStateView(
            icon: Icons.luggage_outlined,
            title: 'Rencana tidak ditemukan',
            subtitle: 'Rencana mungkin sudah dihapus.',
          );
        } else {
          body = PlanBody(plan: saved.plan);
        }
        return Scaffold(
          backgroundColor: h.AppColors.warmIvory,
          appBar: AppBar(
            backgroundColor: h.AppColors.warmIvory,
            foregroundColor: h.AppColors.darkGreen,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Rencana tersimpan',
              style: h.AppTheme.serif(
                size: 20,
                color: h.AppColors.darkGreen,
              ),
            ),
            actions: [
              if (saved != null)
                IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline),
                  color: h.AppColors.danger,
                  onPressed: _hapus,
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }
}