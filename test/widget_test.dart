import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kas_kelas/main.dart';
import 'package:kas_kelas/providers/anggota_provider.dart';

class _FakeAnggotaProvider extends AnggotaProvider {
  @override
  Future<void> loadAnggota({String? query}) async {}
}

void main() {
  testWidgets('KasKelas menampilkan dashboard', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AnggotaProvider>(
        create: (_) => _FakeAnggotaProvider(),
        child: const KasKelasApp(),
      ),
    );

    expect(
      find.text('Ringkasan kas akan ditampilkan di sini.'),
      findsOneWidget,
    );
  });
}
