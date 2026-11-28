import 'package:material_ui/material_ui.dart';

const background = Color(0xFF0A1325);
const profileBackground = Color(0xFF0C1120);
const blue = Color(0xFF005BFF);
const electric = Color(0xFF1300FF);
const orange = Color(0xFFFF6A00);
const amber = Color(0xFFD58E20);
const green = Color(0xFF0BC900);
const muted = Color(0xFFB8BFCE);

final sfuTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  fontFamily: 'Montserrat',
  scaffoldBackgroundColor: background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: blue,
    brightness: Brightness.dark,
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 12, height: 1.3, color: Colors.white),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF080E1B),
    surfaceTintColor: Colors.transparent,
  ),
  dividerTheme: const DividerThemeData(color: Color(0xFF242839), thickness: 1),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: blue,
      foregroundColor: Colors.white,
      minimumSize: const Size(44, 32),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      textStyle: const TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: blue,
      side: const BorderSide(color: electric),
      minimumSize: const Size(44, 28),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      textStyle: const TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white.withValues(alpha: .025),
    hintStyle: const TextStyle(color: muted, fontSize: 13),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
  ),
);

class PortalCard extends StatelessWidget {
  const PortalCard({
    super.key,
    required this.child,
    this.padding = 20,
    this.bottomPadding,
    this.glow = false,
    this.radius = 23,
  });
  final Widget child;
  final double padding, radius;
  final double? bottomPadding;
  final bool glow;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFF050D1D),
      borderRadius: BorderRadius.circular(radius),
    ),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: glow ? const Color(0xFF25205C) : const Color(0xFF170084),
        width: .8,
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          padding + .8,
          padding + .8,
          padding + .8,
          (bottomPadding ?? padding) + .8,
        ),
        child: child,
      ),
    ),
  );
}

class Caption extends StatelessWidget {
  const Caption(this.text, {super.key, this.size = 11, this.color = muted});
  final String text;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: color,
      fontSize: size < 11 ? 11 : size,
      fontWeight: FontWeight.w500,
      height: 1.45,
      letterSpacing: .1,
    ),
  );
}

void notice(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
