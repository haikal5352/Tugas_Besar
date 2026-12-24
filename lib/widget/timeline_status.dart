import 'package:flutter/material.dart';

/// Menampilkan 4 tahap progres pengiriman secara vertikal beserta waktu pembaruan.
class TimelineStatusPengiriman extends StatelessWidget {
  final String statusSaatIni;
  final Map<String, DateTime> riwayatWaktuStatus;

  const TimelineStatusPengiriman({
    super.key,
    required this.statusSaatIni,
    required this.riwayatWaktuStatus,
  });

  static const List<String> tahapan = [
    'Menunggu Pickup',
    'Dalam Perjalanan',
    'Tiba di Kota Tujuan',
    'Diterima',
  ];

  String _formatWaktu(DateTime waktu) {
    const namaBulan = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final bulan = (waktu.month >= 1 && waktu.month <= 12)
        ? namaBulan[waktu.month]
        : '${waktu.month}';
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    return '${waktu.day} $bulan ${waktu.year}, $jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final indeksAktif = tahapan.indexOf(statusSaatIni);

    final warnaSelesai = gelap
        ? const Color(0xFF22C55E)
        : const Color(0xFF16A34A);
    final warnaAktif = gelap
        ? const Color(0xFF60A5FA)
        : const Color(0xFF1D4ED8);
    final warnaBerikutnya = skema.outline;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: List.generate(tahapan.length, (i) {
          final namaTahap = tahapan[i];
          final waktu = riwayatWaktuStatus[namaTahap];
          final isTerakhir = i == tahapan.length - 1;

          final bool selesai =
              indeksAktif >= 0 &&
              (i < indeksAktif || (statusSaatIni == 'Diterima' && i == indeksAktif));
          final bool aktif =
              indeksAktif >= 0 && i == indeksAktif && statusSaatIni != 'Diterima';

          final Color warnaIndikator = selesai
              ? warnaSelesai
              : (aktif ? warnaAktif : warnaBerikutnya);

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (selesai || aktif)
                              ? warnaIndikator
                              : Colors.transparent,
                          border: Border.all(
                            color: warnaIndikator,
                            width: 2,
                          ),
                        ),
                        child: selesai
                            ? const Icon(
                                Icons.check,
                                size: 13,
                                color: Colors.white,
                              )
                            : (aktif
                                  ? Center(
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : null),
                      ),
                      if (!isTerakhir)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            color: selesai ? warnaSelesai : skema.outlineVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isTerakhir ? 0 : 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                namaTahap,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: (selesai || aktif)
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: (selesai || aktif)
                                      ? skema.onSurface
                                      : skema.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (aktif)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: warnaAktif.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Aktif',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: warnaAktif,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          waktu != null
                              ? _formatWaktu(waktu)
                              : 'Menunggu proses',
                          style: TextStyle(
                            fontSize: 11,
                            color: skema.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
