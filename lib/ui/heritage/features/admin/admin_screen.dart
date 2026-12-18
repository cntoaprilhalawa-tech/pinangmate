import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/animations.dart';
import '../../shared/common.dart';
import '../../shared/motifs.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  String _search = '';

  void _openItemForm(BuildContext context, PinangMateStore store,
      {Item? existing}) {
    final bool isEdit = existing != null;
    final TextEditingController namaCtrl =
        TextEditingController(text: existing?.nama ?? '');
    final TextEditingController deskCtrl =
        TextEditingController(text: existing?.deskripsi ?? '');
    final TextEditingController alamatCtrl =
        TextEditingController(text: existing?.alamat ?? '');
    final TextEditingController hargaCtrl =
        TextEditingController(text: (existing?.harga ?? 0).toString());
    final TextEditingController bukaCtrl =
        TextEditingController(text: existing?.jamBuka ?? '08:00');
    final TextEditingController tutupCtrl =
        TextEditingController(text: existing?.jamTutup ?? '17:00');
    Kategori kategori = existing?.kategori ?? Kategori.wisata;
    String asset = existing?.foto ?? kategori.defaultAsset;

    const List<String> assets = [
      'assets/images/masjid_sultan_riau.jpg',
      'assets/images/pulau_penyengat.jpg',
      'assets/images/pantai_trikora.jpg',
      'assets/images/lagoi_bay.jpg',
      'assets/images/kuliner_melayu.jpg',
      'assets/images/penginapan_hotel.jpg',
      'assets/images/event_budaya.jpg',
      'assets/images/hero_banner.jpg',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setModal) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 18, 20, MediaQuery.of(ctx2).viewInsets.bottom + 20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEdit ? 'Ubah Item Demo' : 'Tambah Item Demo Baru',
                      style: AppTheme.serif(size: 20),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: namaCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Nama Lokasi / Event'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<Kategori>(
                      value: kategori,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: Kategori.values
                          .map((k) =>
                              DropdownMenuItem(value: k, child: Text(k.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setModal(() {
                            kategori = v;
                            if (!isEdit) asset = v.defaultAsset;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: assets.contains(asset) ? asset : assets.first,
                      decoration:
                          const InputDecoration(labelText: 'Aset Visual Lokal'),
                      items: assets
                          .map((a) => DropdownMenuItem(
                              value: a, child: Text(a.split('/').last)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModal(() => asset = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: alamatCtrl,
                      decoration: const InputDecoration(labelText: 'Alamat'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: bukaCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Jam Buka (HH:MM)'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: tutupCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Jam Tutup (HH:MM)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Harga / Tiket (Rp)'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: deskCtrl,
                      maxLines: 3,
                      decoration:
                          const InputDecoration(labelText: 'Deskripsi Singkat'),
                    ),
                    const SizedBox(height: 16),
                    EmeraldButton(
                      label: isEdit ? 'Simpan Perubahan' : 'Tambahkan Item',
                      icon: Icons.save_outlined,
                      onPressed: () {
                        final String nama = namaCtrl.text.trim();
                        if (nama.isEmpty) return;
                        final int harga =
                            int.tryParse(hargaCtrl.text.trim()) ?? 0;
                        if (isEdit) {
                          store.updateItem(existing.copyWith(
                            nama: nama,
                            deskripsi: deskCtrl.text.trim(),
                            alamat: alamatCtrl.text.trim(),
                            jamBuka: bukaCtrl.text.trim(),
                            jamTutup: tutupCtrl.text.trim(),
                            harga: harga,
                            kategori: kategori,
                            foto: asset,
                          ));
                        } else {
                          final DateTime now = DateTime.now();
                          store.addItem(Item(
                            id: 'demo-${now.millisecondsSinceEpoch}',
                            nama: nama,
                            deskripsi: deskCtrl.text.trim().isEmpty
                                ? 'Data baru hasil simulasi CRUD panel admin lokal.'
                                : deskCtrl.text.trim(),
                            jamBuka: bukaCtrl.text.trim().isEmpty
                                ? '08:00'
                                : bukaCtrl.text.trim(),
                            jamTutup: tutupCtrl.text.trim().isEmpty
                                ? '17:00'
                                : tutupCtrl.text.trim(),
                            kontak: '-',
                            alamat: alamatCtrl.text.trim().isEmpty
                                ? 'Tanjungpinang'
                                : alamatCtrl.text.trim(),
                            foto: asset,
                            sumber: 'Input Panel Admin Demo',
                            kategori: kategori,
                            harga: harga,
                            ratingSum: 45,
                            ratingCount: 10,
                            lat: 0.9200,
                            lng: 104.4500,
                            aktif: true,
                            updatedAt: now,
                            tanggalMulai: kategori == Kategori.event
                                ? now.add(const Duration(days: 2))
                                : null,
                            tanggalSelesai: kategori == Kategori.event
                                ? now.add(const Duration(days: 4))
                                : null,
                            tag: ['Baru', kategori.label],
                          ));
                        }
                        Navigator.pop(ctx2);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(isEdit
                                  ? 'Item diperbarui.'
                                  : 'Item baru ditambahkan.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final PinangMateStore store = context.watch<PinangMateStore>();
    final List<Item> all = store.allItems;
    final int aktifCount = all.where((i) => i.aktif).length;
    final int eventCount =
        all.where((i) => i.kategori == Kategori.event && i.aktif).length;
    final List<Item> filtered = all.where((i) {
      final String q = _search.trim().toLowerCase();
      return q.isEmpty ||
          i.nama.toLowerCase().contains(q) ||
          i.kategori.label.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Panel Admin Demo (CRUD)')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.antiqueGold,
        foregroundColor: AppColors.deepNight,
        onPressed: () => _openItemForm(context, store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Item'),
      ),
      body: Column(
        children: [
          const PucukRebungBorder(height: 8, flip: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _KpiCard(label: 'Total Item', value: '${all.length}'),
                const SizedBox(width: 8),
                _KpiCard(label: 'Aktif', value: '$aktifCount'),
                const SizedBox(width: 8),
                _KpiCard(label: 'Event Aktif', value: '$eventCount'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau kategori item...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final Item item = filtered[idx];
                return HeritageCard(
                  enterIndex: idx,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      AssetImageBox(
                        path: item.foto,
                        width: 60,
                        height: 60,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                size: 13.5,
                                weight: FontWeight.w700,
                                color: item.aktif
                                    ? AppColors.darkGreen
                                    : AppColors.muted,
                              ),
                            ),
                            Text(
                              '${item.kategori.label} · ${formatPrice(item.harga)}',
                              style: AppTheme.sans(
                                  size: 11.5, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: item.aktif,
                        activeColor: AppColors.emerald,
                        onChanged: (_) => store.toggleItemActive(item.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            size: 20, color: AppColors.emerald),
                        onPressed: () =>
                            _openItemForm(context, store, existing: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 20, color: AppColors.danger),
                        onPressed: () {
                          showDialog<void>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Hapus Item?',
                                  style: AppTheme.serif(size: 18)),
                              content: Text(
                                  'Hapus "${item.nama}" dari daftar demo lokal?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Batal')),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.danger),
                                  onPressed: () {
                                    store.deleteItem(item.id);
                                    Navigator.pop(ctx);
                                  },
                                  child: const Text('Hapus'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;

  const _KpiCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: HeritageCard(
        enterIndex: 0,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        color: AppColors.darkGreen,
        borderColor: AppColors.antiqueGold,
        child: Column(
          children: [
            if (int.tryParse(value) != null)
              CountUp(
                value: int.parse(value),
                style: AppTheme.serif(size: 20, color: AppColors.lightGold),
              )
            else
              Text(value,
                  style: AppTheme.serif(size: 20, color: AppColors.lightGold)),
            Text(label,
                style: AppTheme.sans(size: 11, color: AppColors.warmIvory)),
          ],
        ),
      ),
    );
  }
}
