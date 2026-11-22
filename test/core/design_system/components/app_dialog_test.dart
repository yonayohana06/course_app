import 'package:course_app/core/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppDialog Widget Tests', () {
    testWidgets('renders title, message, and single confirm button',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppDialog(
              title: 'Informasi Penting',
              message: 'Ini adalah pesan dialog pengumuman.',
              confirmLabel: 'Mengerti',
            ),
          ),
        ),
      );

      expect(find.text('Informasi Penting'), findsOneWidget);
      expect(find.text('Ini adalah pesan dialog pengumuman.'), findsOneWidget);
      expect(find.text('Mengerti'), findsOneWidget);
      expect(find.text('Batal'), findsNothing);
    });

    testWidgets('renders both confirm and cancel buttons when cancelLabel provided',
        (tester) async {
      bool confirmed = false;
      bool cancelled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDialog(
              title: 'Konfirmasi Aksi',
              message: 'Apakah Anda yakin ingin melanjutkan?',
              confirmLabel: 'Lanjutkan',
              cancelLabel: 'Batalkan',
              onConfirm: () => confirmed = true,
              onCancel: () => cancelled = true,
            ),
          ),
        ),
      );

      expect(find.text('Konfirmasi Aksi'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsOneWidget);
      expect(find.text('Batalkan'), findsOneWidget);

      await tester.tap(find.text('Lanjutkan'));
      await tester.pump();
      expect(confirmed, isTrue);

      await tester.tap(find.text('Batalkan'));
      await tester.pump();
      expect(cancelled, isTrue);
    });

    testWidgets('renders custom content and custom icon when supplied',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppDialog(
              icon: Icon(Icons.star, key: Key('custom_dialog_icon'), color: Colors.amber),
              title: 'Rating Kursus',
              message: 'Beri penilaian untuk kursus ini',
              content: Text('Custom Content Box'),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('custom_dialog_icon')), findsOneWidget);
      expect(find.text('Rating Kursus'), findsOneWidget);
      expect(find.text('Custom Content Box'), findsOneWidget);
    });

    testWidgets('AppDialog.confirm returns true when confirmed', (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await AppDialog.confirm(
                    context: context,
                    title: 'Hapus Data?',
                    message: 'Data akan terhapus permanen.',
                    confirmLabel: 'Ya, Hapus',
                    cancelLabel: 'Batal',
                    isDestructive: true,
                  );
                },
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Data?'), findsOneWidget);
      expect(find.text('Ya, Hapus'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      await tester.tap(find.text('Ya, Hapus'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('AppDialog.confirm returns false when cancelled', (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await AppDialog.confirm(
                    context: context,
                    title: 'Keluar Akun?',
                    message: 'Apakah Anda ingin keluar?',
                  );
                },
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
    });

    testWidgets('AppDialog.alert shows single button and dismisses',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => AppDialog.alert(
                  context: context,
                  title: 'Sukses',
                  message: 'Operasi berhasil disimpan!',
                  buttonLabel: 'Tutup',
                  type: AppDialogType.success,
                ),
                child: const Text('Buka Alert'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Alert'));
      await tester.pumpAndSettle();

      expect(find.text('Sukses'), findsOneWidget);
      expect(find.text('Operasi berhasil disimpan!'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(find.text('Operasi berhasil disimpan!'), findsNothing);
    });

    testWidgets(
        'renders vertically stacked actions when actionsAxis is Axis.vertical',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppDialog(
              title: 'Hapus Akun',
              message: 'Tindakan ini tidak dapat dibatalkan.',
              confirmLabel: 'Ya, Hapus Akun',
              cancelLabel: 'Batal',
              actionsAxis: Axis.vertical,
              onConfirm: () {},
              onCancel: () {},
            ),
          ),
        ),
      );

      expect(find.text('Ya, Hapus Akun'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
    });
  });
}
