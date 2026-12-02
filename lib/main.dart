import 'package:material_ui/material_ui.dart';

import 'src/api.dart';
import 'src/auth.dart';
import 'src/model.dart';
import 'src/portal.dart';
import 'src/style.dart';

void main() => runApp(const SfuApp());

class SfuApp extends StatelessWidget {
  const SfuApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SFU ? Scholarship Portal',
    debugShowCheckedModeBanner: false,
    theme: sfuTheme,
    home: const _AppWrapper(),
  );
}

class _AppWrapper extends StatefulWidget {
  const _AppWrapper();
  @override
  State<_AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<_AppWrapper> {
  final state = AppState();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await api.restoreSession();
    await state.load();
    if (!mounted) return;
    setState(() => _initialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Color(0xFF223E94),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    final isSignedIn = api.hasSession;
    if (isSignedIn) {
      return Portal(state: state);
    }
    return AuthPage(state: state);
  }
}
