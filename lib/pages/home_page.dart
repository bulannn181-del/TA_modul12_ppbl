
import 'package:flutter/material.dart';

import '../models/setoran.dart';
import '../services/db_helper.dart';
import 'notes_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int halamanAktif = 0;

  final List<Widget> halaman = const [
    DashboardContent(),
    NotesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: halamanAktif,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: halamanAktif,
        onDestinationSelected: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() =>
      _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  int totalSetoran = 0;
  int totalPending = 0;
  double totalBerat = 0;

  List<Setoran> daftarSetoran = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    DBHelper.perubahan.addListener(_onDataChanged);

    muatData();
  }

  void _onDataChanged() {
    muatData();
  }

  @override
  void dispose() {
    DBHelper.perubahan.removeListener(_onDataChanged);
    super.dispose();
  }

  Future<void> muatData() async {
    try {
      final data = await DBHelper.getSetoran();
      final jumlah = await DBHelper.totalSetoran();
      final pending = await DBHelper.totalPending();
      final berat = await DBHelper.totalBerat();

      if (!mounted) return;

      setState(() {
        daftarSetoran = data;
        totalSetoran = jumlah;
        totalPending = pending;
        totalBerat = berat;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: $e'),
        ),
      );
    }
  }

  Future<void> tambahSetoran(
    String nama,
    String jenis,
    double berat,
  ) async {
    try {
      final data = Setoran(
        namaWarga: nama,
        jenisSampah: jenis,
        berat: berat,
        poin: (berat * 10).round(),
        tanggal: DateTime.now().toIso8601String(),
      );

      await DBHelper.tambahSetoran(data);

      await muatData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Setoran berhasil disimpan secara offline!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan setoran: $e'),
        ),
      );
    }
  }

  void tampilkanForm() {
    final namaController = TextEditingController();
    final beratController = TextEditingController();

    String jenis = 'Plastik';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, ubahDialog) {
            return AlertDialog(
              title: const Text('Tambah Setoran'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama penyetor',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: jenis,
                      decoration: const InputDecoration(
                        labelText: 'Jenis sampah',
                        prefixIcon: Icon(Icons.recycling),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        'Plastik',
                        'Kertas',
                        'Kardus',
                        'Logam',
                        'Kaca',
                      ].map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          ubahDialog(() {
                            jenis = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: beratController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Berat sampah (kg)',
                        prefixIcon: Icon(Icons.scale),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    namaController.dispose();
                    beratController.dispose();
                  },
                  child: const Text('Batal'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final nama = namaController.text.trim();

                    final berat = double.tryParse(
                      beratController.text.replaceAll(',', '.'),
                    );

                    if (nama.isEmpty ||
                        berat == null ||
                        berat <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Isi nama dan berat dengan benar!',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    await tambahSetoran(
                      nama,
                      jenis,
                      berat,
                    );

                    namaController.dispose();
                    beratController.dispose();
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String formatTanggal(String tanggal) {
    final date = DateTime.tryParse(tanggal);

    if (date == null) return tanggal;

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final totalPoin = daftarSetoran.fold<int>(
      0,
      (total, item) => total + item.poin,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),

      appBar: AppBar(
        title: const Text(
          'Bank Sampah Cerdas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: muatData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang data',
          ),
        ],
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: muatData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Dashboard Pengelola',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Pantau aktivitas setoran sampah di lingkungan RW.',
                  ),

                  const SizedBox(height: 20),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      kartuStatistik(
                        'Total Setoran',
                        '$totalSetoran',
                        Icons.receipt_long,
                      ),

                      kartuStatistik(
                        'Total Berat',
                        '${totalBerat.toStringAsFixed(1)} kg',
                        Icons.scale,
                      ),

                      kartuStatistik(
                        'Belum Sinkron',
                        '$totalPending',
                        Icons.cloud_upload_outlined,
                      ),

                      kartuStatistik(
                        'Poin Terkumpul',
                        '$totalPoin',
                        Icons.stars,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Setoran Terbaru',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (daftarSetoran.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Belum ada data setoran.',
                          ),
                        ),
                      ),
                    )
                  else
                    ...daftarSetoran.take(5).map((data) {
                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.recycling),
                          ),
                          title: Text(data.namaWarga),
                          subtitle: Text(
                            '${data.jenisSampah} • ${data.berat} kg\n'
                            '${formatTanggal(data.tanggal)} • ${data.poin} poin',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    }),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: tampilkanForm,
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Setoran'),
      ),
    );
  }

  Widget kartuStatistik(
    String judul,
    String nilai,
    IconData ikon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              ikon,
              color: Colors.green.shade700,
              size: 27,
            ),

            Text(
              nilai,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              judul,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
