import 'package:flutter/foundation.dart';
import 'models.dart';

class PinangMateStore extends ChangeNotifier {
  PinangMateStore() {
    _resetItems();
    _seedNotifications();
  }

  UserAccount _user = const UserAccount.tamu();
  bool _onboardingDone = false;
  final List<String> _favorites = [];
  final Map<String, int> _myRatings = {};
  final List<Plan> _plans = [];
  final List<AppNotification> _notifications = [];
  List<Item> _items = [];

  UserAccount get user => _user;
  bool get onboardingDone => _onboardingDone;
  List<String> get favorites => _favorites;
  List<Item> get allItems => List.unmodifiable(_items);
  List<Item> get activeItems => _items.where((i) => i.aktif).toList();
  List<Item> get favoriteItems =>
      _items.where((i) => _favorites.contains(i.id)).toList();
  List<Plan> get plans => List.unmodifiable(_plans);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.dibaca).length;

  Future<void> init() async {}

  void completeOnboarding() {
    _onboardingDone = true;
    notifyListeners();
  }

  void login({required String email, required bool asAdmin}) {
    final raw = email.split('@').first.replaceAll('.', ' ');
    final nama = asAdmin ? 'Admin PinangMate' : _titleCase(raw);
    _user = UserAccount(
      nama: nama,
      email: email,
      kotaAsal: 'Tanjungpinang',
      peran: asAdmin ? 'Admin' : 'Wisatawan',
      isLoggedIn: true,
    );
    notifyListeners();
  }

  void register({
    required String nama,
    required String email,
    required String kotaAsal,
  }) {
    _user = UserAccount(
      nama: nama.trim().isEmpty ? 'Wisatawan' : nama.trim(),
      email: email,
      kotaAsal: kotaAsal,
      peran: 'Wisatawan',
      isLoggedIn: true,
    );
    notifyListeners();
  }

  void logout() {
    _user = const UserAccount.tamu();
    notifyListeners();
  }

  void updateProfile({required String nama, required String kotaAsal}) {
    _user = _user.copyWith(nama: nama, kotaAsal: kotaAsal);
    notifyListeners();
  }

  String _titleCase(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  bool isFavorite(String id) => _favorites.contains(id);

  void toggleFavorite(String id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    notifyListeners();
  }

  int? userRatingFor(String id) => _myRatings[id];

  void submitRating(String id, int star) {
    final i = _items.indexWhere((x) => x.id == id);
    if (i < 0) return;
    final item = _items[i];
    final old = _myRatings[id] ?? 0;
    final newSum = item.ratingSum + star - old;
    final newCount = item.ratingCount + (old == 0 ? 1 : 0);
    _myRatings[id] = star;
    _items[i] = item.copyWith(ratingSum: newSum, ratingCount: newCount);
    notifyListeners();
  }

  Item? getItemById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void toggleItemActive(String id) {
    final i = _items.indexWhere((x) => x.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(aktif: !_items[i].aktif);
    notifyListeners();
  }

  void updateItem(Item item) {
    final i = _items.indexWhere((x) => x.id == item.id);
    if (i >= 0) {
      _items[i] = item;
      notifyListeners();
    }
  }

  void addItem(Item item) {
    _items.insert(0, item);
    notifyListeners();
  }

  void deleteItem(String id) {
    _items.removeWhere((x) => x.id == id);
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    _resetItems();
    _seedNotifications();
    _favorites.clear();
    _myRatings.clear();
    notifyListeners();
  }

  Plan generatePlan(PlanInput input) {
    final pool = activeItems
        .where((i) => input.kategori.contains(i.kategori))
        .toList();

    PlanStay? stay;
    int biayaPenginapan = 0;
    if (input.kategori.contains(Kategori.penginapan) && input.durasi > 1) {
      final penginapanList = pool.where((i) => i.kategori == Kategori.penginapan).toList();
      if (penginapanList.isNotEmpty) {
        final chosen = penginapanList.first;
        stay = PlanStay(item: chosen);
        biayaPenginapan = chosen.harga * (input.durasi - 1);
      }
    }

    final days = <PlanDay>[];
    final slots = ['09:00', '13:00', '16:00', '19:00'];
    final slotEnd = ['11:00', '15:00', '18:00', '21:00'];
    int idx = 0;

    for (int d = 0; d < input.durasi; d++) {
      final tanggal = input.mulai.add(Duration(days: d));
      final aktivitas = <PlanEntry>[];

      for (int s = 0; s < 2; s++) {
        if (idx >= pool.length) break;
        final item = pool[idx++];
        if (item.kategori == Kategori.penginapan && stay?.item.id == item.id) {
          continue;
        }
        aktivitas.add(PlanEntry(
          item: item,
          waktuMulai: slots[s % slots.length],
          waktuSelesai: slotEnd[s % slotEnd.length],
          catatan: item.alamat,
          estimasiBiaya: item.harga,
        ));
      }

      days.add(PlanDay(
        hariKe: d + 1,
        tanggal: tanggal,
        aktivitas: aktivitas,
      ));
    }

    final totalAktivitas = days.fold<int>(0, (sum, d) => sum + d.totalBiaya);
    final total = totalAktivitas + biayaPenginapan;

    final catatan = <String>[];
    if (total > input.anggaran && input.anggaran > 0) {
      catatan.add('Total estimasi melebihi anggaran yang ditentukan.');
    }
    if (days.any((d) => d.aktivitas.isEmpty)) {
      catatan.add('Beberapa hari belum memiliki aktivitas karena data terbatas.');
    }

    final plan = Plan(
      id: 'plan-${DateTime.now().millisecondsSinceEpoch}',
      judul: 'Rencana ${input.durasi} hari',
      input: input,
      hari: days,
      malam: input.durasi > 1 ? input.durasi - 1 : 0,
      totalBiaya: total,
      biayaPenginapan: biayaPenginapan,
      penginapan: stay,
      catatan: catatan,
    );
    _plans.insert(0, plan);
    notifyListeners();
    return plan;
  }

  Plan? getPlanById(String id) {
    for (final p in _plans) {
      if (p.id == id) return p;
    }
    return null;
  }

  void deletePlan(String id) {
    _plans.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void removePlanEntry(String planId, int dayIndex, int entryIndex) {
    final p = getPlanById(planId);
    if (p == null) return;
    if (dayIndex < 0 || dayIndex >= p.hari.length) return;
    final day = p.hari[dayIndex];
    if (entryIndex < 0 || entryIndex >= day.aktivitas.length) return;
    day.aktivitas.removeAt(entryIndex);
    final totalAktivitas = p.hari.fold<int>(0, (sum, d) => sum + d.totalBiaya);
    p.totalBiaya = totalAktivitas + p.biayaPenginapan;
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final i = _notifications.indexWhere((n) => n.id == id);
    if (i >= 0) {
      _notifications[i] = _notifications[i].copyWith(dibaca: true);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].dibaca) {
        _notifications[i] = _notifications[i].copyWith(dibaca: true);
      }
    }
    notifyListeners();
  }

  void _seedNotifications() {
    _notifications
      ..clear()
      ..addAll([
        AppNotification(
          id: 'n1',
          judul: 'Selamat datang di PinangMate',
          pesan: 'Jelajahi destinasi unggulan Kepulauan Riau.',
          waktu: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        AppNotification(
          id: 'n2',
          judul: 'Festival Budaya Melayu',
          pesan: 'Event budaya segera hadir di Tanjungpinang.',
          waktu: DateTime.now().subtract(const Duration(days: 1)),
          dibaca: true,
        ),
      ]);
  }

  void _resetItems() {
    final now = DateTime.now();
    _items = [
      Item(
        id: 'masjid',
        nama: 'Masjid Raya Sultan Riau',
        deskripsi:
            'Masjid bersejarah di Pulau Penyengat yang direnovasi tahun 1832, terkenal dengan warna kuning-hijau, 13 kubah, dan cerita putih telur sebagai campuran...',
        jamBuka: '08:00',
        jamTutup: '17:00',
        alamat: 'Kampung Jambat, Pulau Penyengat',
        foto: 'assets/images/masjid_sultan_riau.jpg',
        sumber: 'Wikipedia',
        kategori: Kategori.wisata,
        harga: 0,
        ratingSum: 10,
        ratingCount: 2,
        lat: 0.919,
        lng: 104.448,
        updatedAt: now,
        tag: ['Sejarah', 'Religi'],
      ),
      Item(
        id: 'gedung-gonggong',
        nama: 'Gedung Gonggong',
        deskripsi:
            'Ikon Kota Tanjungpinang dengan arsitektur unik berbentuk gonggong.',
        alamat: 'Kawasan Laman Boenda, Tepi Laut',
        foto: 'assets/images/gedung_gonggong.jpg',
        kategori: Kategori.wisata,
        harga: 0,
        ratingSum: 5,
        ratingCount: 1,
        lat: 0.915,
        lng: 104.455,
        updatedAt: now,
        tag: ['Kota', 'Foto'],
      ),
      Item(
        id: 'museum-sulaiman',
        nama: 'Museum Sultan Sulaiman Badrul Alamsyah',
        deskripsi: 'Museum yang menyimpan koleksi sejarah Melayu Kepulauan Riau.',
        jamBuka: '08:00',
        jamTutup: '15:00',
        alamat: 'Jl. Ketapang No. 2, Kemboja',
        foto: 'assets/images/museum_sulaiman.jpg',
        kategori: Kategori.wisata,
        harga: 0,
        ratingSum: 5,
        ratingCount: 1,
        lat: 0.921,
        lng: 104.446,
        updatedAt: now,
        tag: ['Sejarah', 'Budaya'],
      ),
      Item(
        id: 'pantai-impian',
        nama: 'Pantai Impian',
        deskripsi: 'Pantai dengan pasir putih dan laut yang jernih.',
        alamat: 'Pantai Impian, Tanjungpinang',
        foto: 'assets/images/pantai_impian.jpg',
        kategori: Kategori.wisata,
        harga: 0,
        ratingSum: 5,
        ratingCount: 1,
        lat: 0.94,
        lng: 104.47,
        updatedAt: now,
        tag: ['Pantai', 'Bahari'],
      ),
      Item(
        id: 'vihara',
        nama: 'Vihara Avalokitesvara Graha',
        deskripsi: 'Vihara megah di tepi laut Tanjungpinang.',
        alamat: 'Jl. WR Supratman Km 14, Tanjungpinang',
        foto: 'assets/images/vihara.jpg',
        kategori: Kategori.wisata,
        harga: 0,
        ratingSum: 0,
        ratingCount: 0,
        lat: 0.932,
        lng: 104.481,
        updatedAt: now,
        tag: ['Religi', 'Budaya'],
      ),
      Item(
        id: 'tugu-pensil',
        nama: 'Tugu Pensil',
        deskripsi: 'Landmark kota Tanjungpinang yang ikonik.',
        alamat: 'Jalan Haji Agus Salim, Tanjungpinang',
        foto: 'assets/images/tugu_pensil.jpg',
        kategori: Kategori.wisata,
        harga: 0,
        ratingSum: 0,
        ratingCount: 0,
        lat: 0.918,
        lng: 104.45,
        updatedAt: now,
        tag: ['Kota', 'Foto'],
      ),
      Item(
        id: 'akau-potong-lembu',
        nama: 'Akau Potong Lembu',
        deskripsi: 'Kuliner khas Tanjungpinang yang wajib dicoba.',
        alamat: 'Tanjungpinang',
        kategori: Kategori.kuliner,
        harga: 10000,
        ratingSum: 0,
        ratingCount: 0,
        updatedAt: now,
        tag: ['Kuliner', 'Seafood'],
      ),
      Item(
        id: 'aston',
        nama: 'Aston Tanjung Pinang Hotel & Conference Center',
        deskripsi: 'Hotel nyaman di pusat kota Tanjungpinang.',
        alamat: 'Tanjungpinang',
        kategori: Kategori.penginapan,
        harga: 740000,
        ratingSum: 0,
        ratingCount: 0,
        updatedAt: now,
        tag: ['Resort', 'Keluarga'],
      ),
      Item(
        id: 'event-budaya',
        nama: 'Festival Budaya Melayu',
        deskripsi: 'Festival budaya tahunan di Tanjungpinang.',
        alamat: 'Tanjungpinang',
        kategori: Kategori.event,
        harga: 0,
        ratingSum: 0,
        ratingCount: 0,
        updatedAt: now,
        tanggalMulai: now.add(const Duration(days: 2)),
        tanggalSelesai: now.add(const Duration(days: 4)),
        tag: ['Budaya', 'Sejarah'],
      ),
    ];
  }
}