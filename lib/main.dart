import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  runApp(const DialApp());
}
