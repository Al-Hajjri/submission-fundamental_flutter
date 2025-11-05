import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:restogo/main.dart';
import 'evaluate_robot.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Search shows results', (tester) async {
    final robot = EvaluateRobot(tester);
    await robot.loadUI(const MyApp());

    await robot.enterSearchQuery('kafein');
    await robot.expectSearchResultsCount(1);
  });
}
