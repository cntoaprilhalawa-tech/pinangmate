String formatRupiah(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final idx = s.length - i;
    buf.write(s[i]);
    if (idx > 1 && idx % 3 == 1) buf.write('.');
  }
  return 'Rp ${buf.toString()}';
}

String formatPrice(int price, {String suffix = ''}) {
  if (price <= 0) return 'Gratis';
  return '${formatRupiah(price)}$suffix';
}

const _bulan = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
const _hari = ['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'];
const _hariSingkat = ['Sen','Sel','Rab','Kam','Jum','Sab','Min'];

String formatTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

String formatTanggalHari(DateTime d) =>
    '${_hariSingkat[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]}';

String formatRentangTanggal(DateTime? a, DateTime? b) {
  if (a == null) return '-';
  if (b == null) return formatTanggal(a);
  return '${a.day} ${_bulan[a.month - 1]} – ${b.day} ${_bulan[b.month - 1]} ${b.year}';
}

String formatWaktuRelatif(DateTime t) {
  final diff = DateTime.now().difference(t);
  if (diff.inMinutes < 1) return 'baru saja';
  if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
  if (diff.inDays < 1) return '${diff.inHours} jam lalu';
  return '${diff.inDays} hari lalu';
}

String formatRating(double rating) => rating.toStringAsFixed(1);