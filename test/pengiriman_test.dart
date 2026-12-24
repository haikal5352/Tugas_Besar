import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:silog_app/data/pengiriman_repository.dart';
import 'package:silog_app/model/barang.dart';
import 'package:silog_app/model/gudang.dart';
import 'package:silog_app/model/pelanggan.dart';
import 'package:silog_app/model/pengiriman.dart';

void main() {
  Gudang buatGudang() => Gudang(
    kode: 'GDG-JKT',
    nama: 'Gudang Jakarta',
    kota: 'Jakarta',
    kapasitas: 1500,
  );

  Barang buatBarang() => Barang(
    kode: 'BRG-01',
    nama: 'Kardus Elektronik',
    hargaSatuan: 250000,
    satuan: 'box',
    beratKg: 4.5,
  );

  Pelanggan buatPelanggan({String alamat = 'Jl. Sudirman No. 10, Jakarta'}) =>
      Pelanggan(
        kode: 'PLG-01',
        nama: 'Budi Santoso',
        telepon: '08123456789',
        alamat: alamat,
      );

  group('Pelanggan', () {
    test('toMap dan fromMap mempertahankan seluruh field', () {
      final awal = buatPelanggan();
      final hasil = Pelanggan.fromMap(awal.toMap());

      expect(hasil.kode, awal.kode);
      expect(hasil.nama, awal.nama);
      expect(hasil.telepon, awal.telepon);
      expect(hasil.alamat, awal.alamat);
    });

    test('alamatRingkas tidak memotong alamat <= 40 karakter', () {
      const alamatPas = 'Jl. Merdeka No. 123, Bandung Jawa Barat';
      final pelanggan = buatPelanggan(alamat: alamatPas);

      expect(alamatPas.length, lessThanOrEqualTo(40));
      expect(pelanggan.alamatRingkas(), alamatPas);
    });

    test('alamatRingkas memotong alamat > 40 karakter dengan elipsis', () {
      const alamatPanjang =
          'Jl. Soekarno Hatta No. 999 Blok C2, Kecamatan Buah Batu, Bandung';
      final pelanggan = buatPelanggan(alamat: alamatPanjang);
      final ringkas = pelanggan.alamatRingkas();

      expect(ringkas.length, 40);
      expect(ringkas.endsWith('...'), isTrue);
      expect(ringkas, '${alamatPanjang.substring(0, 37)}...');
    });
  });

  group('Pengiriman', () {
    test('toMap dan fromMap mempertahankan seluruh field lengkap', () {
      final tanggal = DateTime(2026, 12, 24, 10, 30);
      final pengiriman = Pengiriman(
        resi: 'SLG-2026-0001',
        asal: buatGudang(),
        kotaTujuan: 'Surabaya',
        barang: buatBarang(),
        jumlah: 3,
        tanggalKirim: tanggal,
        pelanggan: buatPelanggan(),
        status: 'Draft',
        kodeModa: 'TRUK',
        ongkosKirim: 450000.0,
      );
      pengiriman.ubahStatus('Menunggu Pickup');
      pengiriman.catatSerahTerima(latitude: -7.2575, longitude: 112.7521);
      pengiriman.fotoBuktiBytes = Uint8List.fromList([1, 2, 3, 4, 255]);
      pengiriman.namaFotoBukti = 'bukti_serah_terima.jpg';

      final hasil = Pengiriman.fromMap(pengiriman.toMap());

      expect(hasil.resi, pengiriman.resi);
      expect(hasil.kotaTujuan, pengiriman.kotaTujuan);
      expect(hasil.jumlah, pengiriman.jumlah);
      expect(hasil.tanggalKirim, tanggal);
      expect(hasil.status, 'Diterima');
      expect(hasil.kodeModa, 'TRUK');
      expect(hasil.ongkosKirim, 450000.0);

      expect(hasil.asal.kode, pengiriman.asal.kode);
      expect(hasil.asal.nama, pengiriman.asal.nama);
      expect(hasil.asal.kota, pengiriman.asal.kota);
      expect(hasil.asal.kapasitas, pengiriman.asal.kapasitas);

      expect(hasil.barang.kode, pengiriman.barang.kode);
      expect(hasil.barang.nama, pengiriman.barang.nama);
      expect(hasil.barang.satuan, pengiriman.barang.satuan);
      expect(hasil.barang.hargaSatuan, pengiriman.barang.hargaSatuan);
      expect(hasil.barang.beratKg, pengiriman.barang.beratKg);

      expect(hasil.pelanggan?.kode, pengiriman.pelanggan?.kode);
      expect(hasil.pelanggan?.nama, pengiriman.pelanggan?.nama);
      expect(hasil.pelanggan?.telepon, pengiriman.pelanggan?.telepon);
      expect(hasil.pelanggan?.alamat, pengiriman.pelanggan?.alamat);

      expect(hasil.latitudeDiterima, -7.2575);
      expect(hasil.longitudeDiterima, 112.7521);
      expect(hasil.fotoBuktiBytes, Uint8List.fromList([1, 2, 3, 4, 255]));
      expect(hasil.namaFotoBukti, 'bukti_serah_terima.jpg');

      expect(hasil.riwayatWaktuStatus.keys, containsAll([
        'Draft',
        'Menunggu Pickup',
        'Diterima',
      ]));
      expect(hasil.riwayatWaktuStatus['Draft'], tanggal);
    });

    test('toMap dan fromMap menangani field opsional bernilai null', () {
      final pengiriman = Pengiriman(
        resi: 'SLG-2026-0002',
        asal: buatGudang(),
        kotaTujuan: 'Semarang',
        barang: buatBarang(),
        jumlah: 1,
        tanggalKirim: DateTime(2026, 12, 24, 9, 0),
      );

      final hasil = Pengiriman.fromMap(pengiriman.toMap());

      expect(hasil.pelanggan, isNull);
      expect(hasil.latitudeDiterima, isNull);
      expect(hasil.longitudeDiterima, isNull);
      expect(hasil.fotoBuktiBytes, isNull);
      expect(hasil.namaFotoBukti, isNull);
      expect(hasil.kodeModa, isNull);
      expect(hasil.ongkosKirim, isNull);
      expect(hasil.status, 'Draft');
    });

    test('status maju berhasil dan mencatat riwayat waktu status', () {
      final pengiriman = Pengiriman(
        resi: 'SLG-2026-0003',
        asal: buatGudang(),
        kotaTujuan: 'Yogyakarta',
        barang: buatBarang(),
        jumlah: 2,
        tanggalKirim: DateTime(2026, 12, 24, 8, 0),
      );

      pengiriman.ubahStatus('Menunggu Pickup');
      pengiriman.ubahStatus('Dalam Perjalanan');
      pengiriman.ubahStatus('Tiba di Kota Tujuan');
      pengiriman.ubahStatus('Diterima');

      expect(pengiriman.status, 'Diterima');
      expect(pengiriman.riwayatWaktuStatus.keys, [
        'Draft',
        'Menunggu Pickup',
        'Dalam Perjalanan',
        'Tiba di Kota Tujuan',
        'Diterima',
      ]);
    });

    test('ubahStatus menolak mundur ke status sebelumnya', () {
      final pengiriman = Pengiriman(
        resi: 'SLG-2026-0004',
        asal: buatGudang(),
        kotaTujuan: 'Medan',
        barang: buatBarang(),
        jumlah: 1,
        tanggalKirim: DateTime(2026, 12, 24, 8, 0),
        status: 'Dalam Perjalanan',
      );

      expect(
        () => pengiriman.ubahStatus('Menunggu Pickup'),
        throwsA(isA<StateError>()),
      );
      expect(pengiriman.status, 'Dalam Perjalanan');
    });
  });

  group('PengirimanRepository (in-memory)', () {
    late Database db;
    late PengirimanRepository repo;

    setUp(() async {
      db = await databaseFactoryMemory.openDatabase(
        'test_pengiriman_${DateTime.now().microsecondsSinceEpoch}.db',
      );
      repo = PengirimanRepository.denganDatabase(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('isiDataAwalJikaKosong mengisi 3 data contoh dan tidak menggandakan', () async {
      await repo.isiDataAwalJikaKosong();
      var daftar = await repo.ambilSemua();
      expect(daftar.length, 3);

      await repo.isiDataAwalJikaKosong();
      daftar = await repo.ambilSemua();
      expect(daftar.length, 3);
    });

    test('isiDataAwalJikaKosong tidak mengisi ulang setelah semua pengiriman dihapus', () async {
      await repo.isiDataAwalJikaKosong();
      var daftar = await repo.ambilSemua();
      expect(daftar.length, 3);

      for (final item in daftar) {
        await repo.hapus(item.resi);
      }
      expect(await repo.ambilSemua(), isEmpty);

      await repo.isiDataAwalJikaKosong();
      daftar = await repo.ambilSemua();
      expect(daftar, isEmpty);
    });

    test('simpan, ambilSemua, perbarui, dan hapus bekerja dengan benar', () async {
      final awal = Pengiriman(
        resi: 'SLG-2026-9001',
        asal: buatGudang(),
        kotaTujuan: 'Denpasar',
        barang: buatBarang(),
        jumlah: 4,
        tanggalKirim: DateTime(2026, 12, 24, 12, 0),
        pelanggan: buatPelanggan(),
        kodeModa: 'UDARA',
        ongkosKirim: 750000,
      );

      await repo.simpan(awal);
      var daftar = await repo.ambilSemua();
      expect(daftar.length, 1);
      expect(daftar.first.resi, 'SLG-2026-9001');
      expect(daftar.first.kodeModa, 'UDARA');
      expect(daftar.first.ongkosKirim, 750000);

      awal.ubahStatus('Menunggu Pickup');
      await repo.perbarui(awal);
      daftar = await repo.ambilSemua();
      expect(daftar.first.status, 'Menunggu Pickup');

      await repo.hapus('SLG-2026-9001');
      daftar = await repo.ambilSemua();
      expect(daftar, isEmpty);
    });

    test('store pengiriman aman berdampingan dengan store stok di db yang sama', () async {
      final stokStore = intMapStoreFactory.store('stok');
      await stokStore.add(db, {'kodeBarang': 'B-1', 'jumlah': 5});

      await repo.isiDataAwalJikaKosong();
      final daftarPengiriman = await repo.ambilSemua();
      final jumlahStok = await stokStore.count(db);

      expect(daftarPengiriman.length, 3);
      expect(jumlahStok, 1);
    });
  });
}
