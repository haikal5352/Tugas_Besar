import 'package:flutter/material.dart';
import '../model/pengiriman.dart';

/// Dialog label pengiriman digital berisi QR kode resi, pengirim, penerima, rute, dan nilai barang.
class KartuResiDialog extends StatelessWidget {
  final Pengiriman pengiriman;

  const KartuResiDialog({super.key, required this.pengiriman});

  String get _payloadQr => '${pengiriman.resi};${pengiriman.barang.nama}';

  String _formatRupiah(double nilai) {
    final str = nilai.toStringAsFixed(0);
    final regExp = RegExp(r'\B(?=(\d{3})+(?!\d))');
    return 'Rp${str.replaceAllMapped(regExp, (m) => '.')}';
  }

  Widget _barisInfo(
    BuildContext context,
    String label,
    String nilai, {
    bool tebal = false,
  }) {
    final skema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: skema.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                fontWeight: tebal ? FontWeight.w700 : FontWeight.w500,
                color: skema.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final penerima = pengiriman.pelanggan;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: skema.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KARTU RESI DIGITAL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: skema.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pengiriman.resi,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: skema.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: skema.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      pengiriman.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: skema.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: skema.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 140,
                        height: 140,
                        child: CustomPaint(
                          painter: _QrResiPainter(data: _payloadQr),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _payloadQr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: skema.outlineVariant),
              const SizedBox(height: 10),
              _barisInfo(context, 'Pengirim', pengiriman.asal.nama, tebal: true),
              _barisInfo(
                context,
                'Rute',
                '${pengiriman.asal.kota} → ${pengiriman.kotaTujuan}',
                tebal: true,
              ),
              _barisInfo(
                context,
                'Barang',
                '${pengiriman.barang.nama} x${pengiriman.jumlah}',
              ),
              _barisInfo(
                context,
                'Nilai Barang',
                _formatRupiah(pengiriman.nilaiBarang),
                tebal: true,
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: skema.outlineVariant),
              const SizedBox(height: 8),
              if (penerima != null) ...[
                _barisInfo(context, 'Penerima', penerima.nama, tebal: true),
                _barisInfo(context, 'Telepon', penerima.telepon),
                _barisInfo(context, 'Alamat', penerima.alamat),
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'Data penerima belum tersedia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: skema.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QrResiPainter extends CustomPainter {
  final String data;

  const _QrResiPainter({required this.data});

  static const int _ukuran = 21;

  bool _adalahFinder(int r, int c) {
    final kiriAtas = r < 7 && c < 7;
    final kananAtas = r < 7 && c >= _ukuran - 7;
    final kiriBawah = r >= _ukuran - 7 && c < 7;
    return kiriAtas || kananAtas || kiriBawah;
  }

  bool _nilaiFinder(int r, int c) {
    final lr = r >= _ukuran - 7 ? r - (_ukuran - 7) : r;
    final lc = c >= _ukuran - 7 ? c - (_ukuran - 7) : c;
    if (lr == 0 || lr == 6 || lc == 0 || lc == 6) return true;
    if (lr >= 2 && lr <= 4 && lc >= 2 && lc <= 4) return true;
    return false;
  }

  bool _isiModul(int r, int c) {
    if (_adalahFinder(r, c)) {
      return _nilaiFinder(r, c);
    }
    if ((r == 7 && c < 8) ||
        (c == 7 && r < 8) ||
        (r == 7 && c >= _ukuran - 8) ||
        (c == _ukuran - 8 && r < 8) ||
        (r == _ukuran - 8 && c < 8) ||
        (c == 7 && r >= _ukuran - 8)) {
      return false;
    }
    var hash = 2166136261;
    for (final code in data.codeUnits) {
      hash ^= code;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    final campuran = hash ^ (r * 31 + c * 17) ^ (r * c * 13);
    return (campuran & 1) == 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint()..color = const Color(0xFF0F172A);
    final sel = size.width / _ukuran;

    for (var r = 0; r < _ukuran; r++) {
      for (var c = 0; c < _ukuran; c++) {
        if (_isiModul(r, c)) {
          canvas.drawRect(
            Rect.fromLTWH(c * sel, r * sel, sel + 0.2, sel + 0.2),
            cat,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrResiPainter oldDelegate) =>
      oldDelegate.data != data;
}
