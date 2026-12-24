class Pelanggan {
  final String kode;
  final String nama;
  final String telepon;
  final String alamat;

  Pelanggan({
    required this.kode,
    required this.nama,
    required this.telepon,
    required this.alamat,
  });

  String alamatRingkas() {
    if (alamat.length <= 40) {
      return alamat;
    }
    return '${alamat.substring(0, 37)}...';
  }

  Map<String, Object?> toMap() => {
    'kode': kode,
    'nama': nama,
    'telepon': telepon,
    'alamat': alamat,
  };

  factory Pelanggan.fromMap(Map<String, Object?> map) => Pelanggan(
    kode: map['kode'] as String,
    nama: map['nama'] as String,
    telepon: map['telepon'] as String,
    alamat: map['alamat'] as String,
  );

  @override
  String toString() => '$kode - $nama ($telepon)';
}