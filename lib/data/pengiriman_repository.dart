import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';
import '../model/pengiriman.dart';
import 'data_contoh.dart';

class PengirimanRepository {
  static final PengirimanRepository instance = PengirimanRepository._();
  PengirimanRepository._();

  /// Konstruktor khusus pengujian (mis. dengan database in-memory).
  PengirimanRepository.denganDatabase(Database db) : _db = db;

  Database? _db;
  Future<Database>? _membukaDb;
  final _store = stringMapStoreFactory.store('pengiriman');
  final _metaStore = StoreRef<String, Object?>('pengiriman_meta');
  static const _kunciDataAwalTerisi = 'data_awal_terisi';

  Future<Database> get _database async {
    if (_db != null) return _db!;
    _membukaDb ??= _bukaDatabase();
    _db = await _membukaDb;
    return _db!;
  }

  Future<Database> _bukaDatabase() async {
    if (kIsWeb) {
      return databaseFactoryWeb.openDatabase('silog.db');
    }
    final dir = await getApplicationDocumentsDirectory();
    return databaseFactoryIo.openDatabase('${dir.path}/silog.db');
  }

  /// CREATE / UPSERT berdasarkan resi
  Future<void> simpan(Pengiriman pengiriman) async {
    final db = await _database;
    await _store.record(pengiriman.resi).put(db, pengiriman.toMap());
  }

  /// READ - seluruh data pengiriman, diurutkan dari tanggal terbaru
  Future<List<Pengiriman>> ambilSemua({
    String? status,
    String? kataKunci,
  }) async {
    final db = await _database;
    final daftarFilter = <Filter>[];
    if (status != null && status.isNotEmpty) {
      daftarFilter.add(Filter.equals('status', status));
    }
    if (kataKunci != null && kataKunci.trim().isNotEmpty) {
      final pola = RegExp(
        RegExp.escape(kataKunci.trim()),
        caseSensitive: false,
      );
      daftarFilter.add(
        Filter.or([
          Filter.matchesRegExp('resi', pola),
          Filter.matchesRegExp('kotaTujuan', pola),
        ]),
      );
    }

    final Filter? filter = daftarFilter.isEmpty
        ? null
        : (daftarFilter.length == 1
              ? daftarFilter.first
              : Filter.and(daftarFilter));

    final finder = Finder(
      filter: filter,
      sortOrders: [SortOrder('tanggalKirim', false)],
    );
    final rekaman = await _store.find(db, finder: finder);
    return rekaman.map((r) => Pengiriman.fromMap(r.value)).toList();
  }

  /// UPDATE
  Future<void> perbarui(Pengiriman pengiriman) async {
    final db = await _database;
    await _store.record(pengiriman.resi).update(db, pengiriman.toMap());
  }

  /// DELETE berdasarkan resi
  Future<void> hapus(String resi) async {
    final db = await _database;
    await _store.record(resi).delete(db);
  }

  /// Mengisi 3 data contoh awal hanya sekali saat pertama kali aplikasi dibuka.
  Future<void> isiDataAwalJikaKosong() async {
    final db = await _database;
    final sudahTerisi =
        await _metaStore.record(_kunciDataAwalTerisi).get(db) == true;
    if (sudahTerisi) return;

    final jumlah = await _store.count(db);
    if (jumlah > 0) {
      await _metaStore.record(_kunciDataAwalTerisi).put(db, true);
      return;
    }

    for (final item in dataPengiriman) {
      await _store.record(item.resi).put(db, item.toMap());
    }
    await _metaStore.record(_kunciDataAwalTerisi).put(db, true);
  }
}
