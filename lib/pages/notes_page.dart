
import 'package:flutter/material.dart';

import '../models/setoran.dart';
import '../services/db_helper.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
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

      if (!mounted) return;

      setState(() {
        daftarSetoran = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat riwayat: $e'),
        ),
      );
    }
  }

  Future<void> simpanSetoran({
    int? id,
    required String nama,
    required String jenis,
    required double berat,
  }) async {
    try {
      final data = Setoran(
        id: id,
        namaWarga: nama,
        jenisSampah: jenis,
        berat: berat,
        poin: (berat * 10).round(),
        tanggal: DateTime.now().toIso8601String(),
        dirty: 1,
      );

      if (id == null) {
        await DBHelper.tambahSetoran(data);
      } else {
        await DBHelper.updateSetoran(data);
      }

      await muatData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            id == null
                ? 'Setoran berhasil ditambahkan!'
                : 'Setoran berhasil diperbarui!',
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

  Future<void> hapusSetoran(Setoran data) async {
    if (data.id == null) return;

    try {
      await DBHelper.hapusSetoran(data.id!);
      await muatData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Setoran berhasil dihapus!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus setoran: $e'),
        ),
      );
    }
  }

  void tampilkanForm({Setoran? data}) {
    final namaController = TextEditingController(
      text: data?.namaWarga ?? '',
    );

    final beratController = TextEditingController(
      text: data?.berat.toString() ?? '',
    );

    String jenis = data?.jenisSampah ?? 'Plastik';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, ubahDialog) {
            return AlertDialog(
              title: Text(
                data == null
                    ? 'Tambah Setoran'
                    : 'Edit Setoran',
              ),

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
                        return DropdownMenuItem<String>(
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
                            'Periksa nama dan berat sampah!',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    await simpanSetoran(
                      id: data?.id,
                      nama: nama,
                      jenis: jenis,
                      berat: berat,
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Setoran',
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
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : daftarSetoran.isEmpty
              ? RefreshIndicator(
                  onRefresh: muatData,
                  child: ListView(
                    children: const [
                      SizedBox(height: 200),
                      Center(
                        child: Text(
                          'Belum ada riwayat setoran.',
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: muatData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: daftarSetoran.length,
                    itemBuilder: (context, index) {
                      final data = daftarSetoran[index];

                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            child: const Icon(
                              Icons.recycling,
                              color: Colors.green,
                            ),
                          ),

                          title: Text(
                            data.namaWarga,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          subtitle: Text(
                            '${data.jenisSampah} • ${data.berat} kg\n'
                            '${formatTanggal(data.tanggal)} • '
                            '${data.poin} poin',
                          ),

                          isThreeLine: true,

                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                tampilkanForm(data: data);
                              } else if (value == 'hapus') {
                                hapusSetoran(data);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'hapus',
                                child: Text('Hapus'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => tampilkanForm(),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Setoran'),
      ),
    );
  }
}
