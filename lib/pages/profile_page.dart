
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  final TextEditingController rwController = TextEditingController();

  String namaRW = 'RW 01';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muatProfil();
  }

  Future<void> muatProfil() async {
    final nama = await prefs.getString('nama_rw');

    if (!mounted) return;

    setState(() {
      namaRW = nama ?? 'RW 01';
      loading = false;
    });
  }

  Future<void> simpanRW() async {
    rwController.text = namaRW;

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Identitas Bank Sampah'),
          content: TextField(
            controller: rwController,
            decoration: const InputDecoration(
              labelText: 'Nama RW',
              hintText: 'Contoh: RW 01',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  rwController.text.trim(),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (hasil == null || hasil.isEmpty) return;

    await prefs.setString('nama_rw', hasil);

    if (!mounted) return;

    setState(() {
      namaRW = hasil;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Identitas RW berhasil disimpan'),
      ),
    );
  }

  Future<void> logout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    await Supabase.instance.client.auth.signOut();
  }

  @override
  void dispose() {
    rwController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email =
        Supabase.instance.client.auth.currentUser?.email ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengelola'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 15),
                CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.green.shade100,
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: Colors.green.shade800,
                  ),
                ),
                const SizedBox(height: 15),
                const Center(
                  child: Text(
                    'Pengelola Bank Sampah',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.email_outlined,
                      color: Colors.green,
                    ),
                    title: const Text('Email Akun'),
                    subtitle: Text(email),
                  ),
                ),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.location_city,
                      color: Colors.green,
                    ),
                    title: const Text('Identitas Bank Sampah'),
                    subtitle: Text(namaRW),
                    trailing: IconButton(
                      onPressed: simpanRW,
                      icon: const Icon(Icons.edit),
                    ),
                  ),
                ),

                Card(
                  child: const ListTile(
                    leading: Icon(
                      Icons.cloud_off,
                      color: Colors.orange,
                    ),
                    title: Text('Mode Penyimpanan'),
                    subtitle: Text(
                      'Data tersimpan secara lokal dan dapat diakses offline.',
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton.icon(
                  onPressed: logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                ),
              ],
            ),
    );
  }
}
