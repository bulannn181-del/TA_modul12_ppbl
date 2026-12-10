
class Setoran {
  final int? id;
  final String namaWarga;
  final String jenisSampah;
  final double berat;
  final int poin;
  final String tanggal;
  final int dirty;

  Setoran({
    this.id,
    required this.namaWarga,
    required this.jenisSampah,
    required this.berat,
    required this.poin,
    required this.tanggal,
    this.dirty = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_warga': namaWarga,
      'jenis_sampah': jenisSampah,
      'berat': berat,
      'poin': poin,
      'tanggal': tanggal,
      'dirty': dirty,
    };
  }

  factory Setoran.fromMap(Map<String, dynamic> map) {
    return Setoran(
      id: (map['id'] as num?)?.toInt(),
      namaWarga: map['nama_warga']?.toString() ?? '',
      jenisSampah: map['jenis_sampah']?.toString() ?? '',
      berat: (map['berat'] as num?)?.toDouble() ?? 0,
      poin: (map['poin'] as num?)?.toInt() ?? 0,
      tanggal: map['tanggal']?.toString() ?? '',
      dirty: (map['dirty'] as num?)?.toInt() ?? 1,
    );
  }
}
