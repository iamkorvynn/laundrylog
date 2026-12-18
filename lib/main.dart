import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'data/database_helper.dart';
import 'data/laundry_repository.dart';
import 'services/notification_service.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final databaseHelper = DatabaseHelper();
  final repository = SqliteLaundryRepository(databaseHelper);
  final reminders = LocalNotificationService();
  final controller = AppController(
    repository: repository,
    reminders: reminders,
  );
  runApp(LaundryLogApp(controller: controller));
}
