import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sisca/core/widgets/empty_state.dart';

void main() {
  testWidgets('EmptyState menampilkan judul', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(icon: Icons.inbox, title: 'Belum ada data'),
        ),
      ),
    );

    expect(find.text('Belum ada data'), findsOneWidget);
  });
}
