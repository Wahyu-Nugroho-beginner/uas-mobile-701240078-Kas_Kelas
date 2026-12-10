import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/anggota_provider.dart';
import 'screens/anggota/anggota_form_screen.dart';
import 'screens/anggota/anggota_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AnggotaProvider(),
      child: const KasKelasApp(),
    ),
  );
}

class KasKelasApp extends StatelessWidget {
  const KasKelasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KasKelas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDAA520),
        ),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _titles = [
    'Dashboard',
    'Anggota',
    'Tagihan',
    'Transaksi',
    'Laporan',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _PlaceholderPage(message: 'Ringkasan kas akan ditampilkan di sini.'),
      const AnggotaScreen(),
      const _PlaceholderPage(message: 'Fitur tagihan akan tersedia berikutnya.'),
      const _PlaceholderPage(message: 'Fitur transaksi akan tersedia berikutnya.'),
      const _PlaceholderPage(message: 'Laporan keuangan akan tersedia berikutnya.'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _PlaceholderPage(
                    message: 'Pengaturan aplikasi akan tersedia berikutnya.',
                    showAppBar: true,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              tooltip: 'Tambah anggota',
              onPressed: () {
                Navigator.of(context).push<AnggotaFormResult>(
                  MaterialPageRoute(
                    builder: (_) => const AnggotaFormScreen(),
                  ),
                );
              },
              child: const Icon(Icons.person_add_alt_1),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Anggota',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Tagihan',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.message,
    this.showAppBar = false,
  });

  final String message;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );

    if (!showAppBar) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: content,
    );
  }
}