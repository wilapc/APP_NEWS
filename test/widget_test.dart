import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/main.dart';
import 'package:news_app/services/news_api_service.dart';
import 'package:news_app/services/storage_service.dart';

void main() {
  testWidgets('MyApp smoke test - arranca sin errores', (WidgetTester tester) async {
    final apiService = NewsApiService();
    final storageService = StorageService();

    await tester.pumpWidget(
      MyApp(
        apiService: apiService,
        storageService: storageService,
      ),
    );

    // Verifica que la app carga y muestra el título
    expect(find.text('Noticias'), findsOneWidget);
  });
}
