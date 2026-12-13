import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/app/recovery_app.dart';

void main() {
  testWidgets('l’écran de secours est en français et propose la restauration', (tester) async {
    await tester.pumpWidget(const RecoveryApp(error: 'base illisible'));

    expect(find.text('L’application ne peut pas s’ouvrir.'), findsOneWidget);
    expect(find.text('base illisible'), findsOneWidget);
    expect(find.text('Restaurer une sauvegarde'), findsOneWidget);
  });
}
