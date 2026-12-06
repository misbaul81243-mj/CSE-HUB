import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/cse_hub_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CseHubApp());
}
