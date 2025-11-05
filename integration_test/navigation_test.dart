import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:restogo/main.dart';
import 'evaluate_robot.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('should navigate between home, favorite, and settings', (
    tester,
  ) async {
    final robot = EvaluateRobot(tester);
    await robot.loadUI(const MyApp());

    await robot.tapBottomNavHome();
    await robot.tapBottomNavFavorite();
    await robot.tapBottomNavSettings();
  });
}
