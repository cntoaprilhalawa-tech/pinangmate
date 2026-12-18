import 'package:flutter/material.dart';

enum Kategori { wisata, penginapan, kuliner, event }

extension KategoriExt on Kategori {
  String get label => switch (this) {
        Kategori.wisata => 'Wisata',
        Kategori.penginapan => 'Penginapan',
        Kategori.kuliner => 'Kuliner',
        Kategori.event => 'Event',
      };

  String get kode => switch (this) {
        Kategori.wisata => 'wisata',
        Kategori.penginapan => 'penginapan',
        Kategori.kuliner => 'kuliner',
        Kategori.event => 'event',
      };

  IconData get icon => switch (this) {
        Kategori.wisata => Icons.landscape_rounded,
        Kategori.penginapan => Icons.hotel_rounded,
        Kategori.kuliner => Icons.restaurant_rounded,
        Kategori.event => Icons.celebration_rounded,
      };

  String get defaultAsset => 'assets/images/placeholder.jpg';
}

class KategoriX {
  static Kategori fromKode(String? kode) => switch (kode) {
        'penginapan' => Kategori.penginapan,
        'kuliner' => Kategori.kuliner,
        'event' => Kategori.event,
        _ => Kategori.wisata,
      };
}

enum EventStatus { akanDatang, berlangsung, selesai }

extension EventStatusX on EventStatus {
  String get label => switch (this) {
        EventStatus.akanDatang => 'Akan datang',
        EventStatus.berlangsung => 'Berlangsung',
        EventStatus.selesai => 'Selesai',
      };

  Color get color => switch (this) {
        EventStatus.akanDatang => const Color(0xFF0B5D43),
        EventStatus.berlangsung => const Color(0xFFD9822B),
        EventStatus.selesai => const Color(0xFF5D6A64),
      };
}

class Item {
  final String id;
  final String nama;
  final String deskripsi;
  final String jamBuka;
  final String jamTutup;
  final String kontak;
  final String alamat;
  final String foto;
  final String sumber;
  final Kategori kategori;
  final int harga;
  final int ratingSum;
  final int ratingCount;
  final double lat;
  final double lng;
  final bool aktif;
  final DateTime updatedAt;
  final DateTime? tanggalMulai;
  final DateTime? tanggalSelesai;
  final List<String> tag;

  Item({
    required this.id,
    required this.nama,
    this.deskripsi = '',
    this.jamBuka = '08:00',
    this.jamTutup = '17:00',
    this.kontak = '-',
    this.alamat = 'Tanjungpinang',
    this.foto = '',
    this.sumber = '-',
    this.kategori = Kategori.wisata,
    this.harga = 0,
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.lat = 0,
    this.lng = 0,
    this.aktif = true,
    DateTime? updatedAt,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.tag = const [],
  }) : updatedAt = updatedAt ?? DateTime.now();

  double get rating => ratingCount == 0 ? 0 : ratingSum / ratingCount;
  String get jamLabel => '$jamBuka–$jamTutup';
  bool get isOpenNow => aktif;

  EventStatus? get eventStatus {
    if (kategori != Kategori.event) return null;
    final now = DateTime.now();
    if (tanggalMulai != null && now.isBefore(tanggalMulai!)) {
      return EventStatus.akanDatang;
    }
    if (tanggalSelesai != null && now.isAfter(tanggalSelesai!)) {
      return EventStatus.selesai;
    }
    return EventStatus.berlangsung;
  }

  Item copyWith({
    String? nama,
    String? deskripsi,
    String? alamat,
    String? jamBuka,
    String? jamTutup,
    int? harga,
    Kategori? kategori,
    String? foto,
    int? ratingSum,
    int? ratingCount,
    bool? aktif,
  }) {
    return Item(
      id: id,
      nama: nama ?? this.nama,
      deskripsi: deskripsi ?? this.deskripsi,
      jamBuka: jamBuka ?? this.jamBuka,
      jamTutup: jamTutup ?? this.jamTutup,
      kontak: kontak,
      alamat: alamat ?? this.alamat,
      foto: foto ?? this.foto,
      sumber: sumber,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      ratingSum: ratingSum ?? this.ratingSum,
      ratingCount: ratingCount ?? this.ratingCount,
      lat: lat,
      lng: lng,
      aktif: aktif ?? this.aktif,
      updatedAt: DateTime.now(),
      tanggalMulai: tanggalMulai,
      tanggalSelesai: tanggalSelesai,
      tag: tag,
    );
  }
}

class PlanInput {
  final DateTime mulai;
  final int durasi;
  final int anggaran;
  final List<Kategori> kategori;
  final List<String> minat;
  final String prioritas;

  const PlanInput({
    required this.mulai,
    required this.durasi,
    required this.anggaran,
    required this.kategori,
    required this.minat,
    required this.prioritas,
  });
}

class PlanEntry {
  final Item item;
  final String waktuMulai;
  final String waktuSelesai;
  final String catatan;
  final int estimasiBiaya;

  const PlanEntry({
    required this.item,
    required this.waktuMulai,
    required this.waktuSelesai,
    this.catatan = '',
    this.estimasiBiaya = 0,
  });
}

class PlanDay {
  final int hariKe;
  final DateTime tanggal;
  final List<PlanEntry> aktivitas;

  const PlanDay({
    required this.hariKe,
    required this.tanggal,
    required this.aktivitas,
  });

  int get totalBiaya =>
      aktivitas.fold<int>(0, (sum, e) => sum + e.estimasiBiaya);
}

class PlanStay {
  final Item item;
  const PlanStay({required this.item});
}

class Plan {
  final String id;
  final String judul;
  final PlanInput input;
  final List<PlanDay> hari;
  final int malam;
  int totalBiaya;
  int biayaPenginapan;
  PlanStay? penginapan;
  final List<String> catatan;

  Plan({
    required this.id,
    required this.judul,
    required this.input,
    required this.hari,
    required this.malam,
    required this.totalBiaya,
    this.biayaPenginapan = 0,
    this.penginapan,
    this.catatan = const [],
  });

  int get sisaAnggaran => input.anggaran - totalBiaya;
}

class UserAccount {
  final String nama;
  final String email;
  final String kotaAsal;
  final String peran;
  final bool isLoggedIn;

  const UserAccount({
    required this.nama,
    required this.email,
    required this.kotaAsal,
    required this.peran,
    required this.isLoggedIn,
  });

  const UserAccount.tamu()
      : nama = 'Tamu',
        email = '',
        kotaAsal = '',
        peran = 'Tamu',
        isLoggedIn = false;

  UserAccount copyWith({
    String? nama,
    String? email,
    String? kotaAsal,
    String? peran,
    bool? isLoggedIn,
  }) {
    return UserAccount(
      nama: nama ?? this.nama,
      email: email ?? this.email,
      kotaAsal: kotaAsal ?? this.kotaAsal,
      peran: peran ?? this.peran,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

class AppNotification {
  final String id;
  final String judul;
  final String pesan;
  final DateTime waktu;
  final bool dibaca;
  final String routeTarget;

  const AppNotification({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.waktu,
    this.dibaca = false,
    this.routeTarget = '/home',
  });

  AppNotification copyWith({bool? dibaca}) {
    return AppNotification(
      id: id,
      judul: judul,
      pesan: pesan,
      waktu: waktu,
      dibaca: dibaca ?? this.dibaca,
      routeTarget: routeTarget,
    );
  }
}