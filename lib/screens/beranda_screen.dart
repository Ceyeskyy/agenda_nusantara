import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import 'daftar_tugas_screen.dart';
import 'pengaturan_screen.dart';
import 'tambah_tugas_screen.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  @override
  void initState() {
    super.initState();

    // Load task setelah widget selesai build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<TaskProvider>().loadTasks();
    });
  }

  String _getDayName(int weekday) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final dateStr =
        '${_getDayName(now.weekday)}, '
        '${now.day} '
        '${_getMonthName(now.month)} '
        '${now.year}';

    return Scaffold(
      backgroundColor: Colors.grey[50],

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SafeArea(
          child: AppBar(
            title: const Text(
              'Beranda',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: const Color.fromARGB(255, 51, 125, 105),
            elevation: 0.5,
            automaticallyImplyLeading: false,
          ),
        ),
      ),

      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // Greeting
                const Text(
                  'Halo, User! 👋',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                Text(
                  dateStr,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),

                const SizedBox(height: 20),

                // Statistik
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'TUGAS SELESAI',
                        value: provider.totalSelesai.toString(),
                        color: const Color(0xFF1565C0),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _StatCard(
                        label: 'BELUM SELESAI',
                        value: provider.totalBelumSelesai.toString(),
                        color: const Color(0xFFE53935),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Grafik mingguan
                _GrafikMingguan(selesaiPerHari: provider.selesaiPerHari),

                const SizedBox(height: 24),

                // Tombol navigasi
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,

                  children: [
                    _NavButton(
                      icon: Icons.add_task,
                      label: 'Tambah Tugas\nPenting',
                      color: const Color(0xFFE53935),

                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const TambahTugasScreen(category: 'penting'),
                          ),
                        );

                        if (!context.mounted) return;

                        context.read<TaskProvider>().loadTasks();
                      },
                    ),

                    _NavButton(
                      icon: Icons.add_circle_outline,
                      label: 'Tambah Tugas\nBiasa',
                      color: const Color(0xFF43A047),

                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const TambahTugasScreen(category: 'biasa'),
                          ),
                        );

                        if (!context.mounted) return;

                        context.read<TaskProvider>().loadTasks();
                      },
                    ),

                    _NavButton(
                      icon: Icons.task,
                      label: 'Daftar Tugas',
                      color: const Color(0xFF1565C0),

                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DaftarTugasScreen(),
                          ),
                        );

                        if (!context.mounted) return;

                        context.read<TaskProvider>().loadTasks();
                      },
                    ),

                    _NavButton(
                      icon: Icons.settings_outlined,
                      label: 'Pengaturan',
                      color: const Color(0xFF546E7A),

                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PengaturanScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Widget Statistik
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              letterSpacing: 0.5,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Widget Tombol Navigasi
class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),

              child: Icon(icon, color: color, size: 28),
            ),

            const SizedBox(height: 8),

            Text(
              label,
              textAlign: TextAlign.center,

              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget Grafik Mingguan
class _GrafikMingguan extends StatelessWidget {
  final Map<String, int> selesaiPerHari;

  const _GrafikMingguan({required this.selesaiPerHari});

  // Ambil nama hari dari DateTime
  String _getNamaHari(String dateKey) {
    final parts = dateKey.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return hari[date.weekday - 1]; // weekday: 1=Sen, 7=Min
  }

  @override
  Widget build(BuildContext context) {
    final entries = selesaiPerHari.entries.toList();
    final maxVal = entries.isEmpty
        ? 1
        : entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final peak = maxVal == 0 ? 1 : maxVal;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TUGAS SELESAI / HARI [BONUS]',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              letterSpacing: 0.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(entries.length, (i) {
                final val = entries[i].value;
                final barHeight = (val / peak) * 64;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (val > 0)
                      Text(
                        '$val',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                    const SizedBox(height: 2),
                    Container(
                      width: 28,
                      height: barHeight < 4 ? 4 : barHeight,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0).withValues(alpha:
                          val == 0 ? 0.15 : 0.85,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          // Label hari dinamis, ikut tanggal yang sebenarnya
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: entries.map((e) {
              return Text(
                _getNamaHari(e.key), // ← dinamis dari tanggal
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
