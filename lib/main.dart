import 'package:material_ui/material_ui.dart';

import 'src/auth.dart';
import 'src/style.dart';

void main() => runApp(const SfuApp());

class SfuApp extends StatelessWidget {
  const SfuApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SFU ? Scholarship Portal',
    debugShowCheckedModeBanner: false,
    theme: sfuTheme,
    home: const AuthPage(),
  );
}
