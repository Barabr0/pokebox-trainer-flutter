import 'package:flutter/material.dart';

import '../constants/api_constant.dart';
import '../routes/app_routing.dart';
import '../services/api_service.dart';
import '../services/collection_store.dart';
import '../widgets/common.dart';

class ProfileAboutScreen extends StatefulWidget {
  const ProfileAboutScreen({super.key});

  @override
  State<ProfileAboutScreen> createState() => _ProfileAboutScreenState();
}

class _ProfileAboutScreenState extends State<ProfileAboutScreen> {
  // GANTI dengan identitas Anda
  static const _studentName = 'MARSHA BARA SUWARNA';
  static const _studentClass = 'XII RPL 1';
  static const _attendanceNumber = 'NO. 11';

  late Future<Map<String, dynamic>> _user = api.getUser();
  bool _loggingOut = false;

  Future<void> _logout() async {
    if (!await confirm(context, 'Logout?', 'Anda akan keluar dari akun.')) {
      return;
    }
    if (!mounted) return;
    setState(() => _loggingOut = true);
    final navigator = Navigator.of(context);
    try {
      await api.logout();
    } catch (_) {
      // Token lokal tetap dihapus
    }
    collection.clear();
    navigator.pushNamedAndRemoveUntil(AppRouting.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FutureBuilder<Map<String, dynamic>>(
          future: _user,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorRetry('${snapshot.error}',
                  onRetry: () => setState(() {
                        _user = api.getUser();
                      }));
            }
            return _section('Profil Trainer', [
              _row('Nama akun', '${snapshot.data!['name']}'),
              _row('Email', '${snapshot.data!['email']}'),
            ]);
          },
        ),
        const SizedBox(height: 12),
        _section('Pembuat Aplikasi', [
          _row('Nama', _studentName),
          _row('Kelas', _studentClass),
          _row('No. Absen', _attendanceNumber),
          _row('URL Public API', ApiConstant.publicApiUrl),
        ]),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: Colors.red, foregroundColor: Colors.white),
          onPressed: _loggingOut ? null : _logout,
          icon: const Icon(Icons.logout),
          label: Text(_loggingOut ? 'Keluar...' : 'Logout'),
        ),
      ],
    );
  }

  Widget _section(String title, List<Widget> rows) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              ...rows,
            ],
          ),
        ),
      );

  Widget _row(String label, String value) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: SelectableText(value, style: const TextStyle(fontSize: 16)),
      );
}
