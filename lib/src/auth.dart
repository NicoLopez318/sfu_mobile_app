import 'package:material_ui/material_ui.dart';

import 'portal.dart';
import 'style.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      username = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool signup = false, hidden = true, remember = false;
  @override
  void dispose() {
    for (final c in [email, username, password, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? validate(String label, String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required';
    if (label == 'Email' &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    if (label == 'Password' && text.length < 6) {
      return 'Use at least 6 characters';
    }
    if (label == 'Confirm password' && value != password.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Widget input(
    String label,
    TextEditingController controller, {
    bool secret = false,
    bool small = false,
  }) => TextFormField(
    controller: controller,
    obscureText: secret && hidden,
    style: TextStyle(fontFamily: 'Roboto', fontSize: small ? 12 : 14),
    keyboardType: label == 'Email'
        ? TextInputType.emailAddress
        : TextInputType.text,
    decoration: InputDecoration(
      isDense: true,
      filled: false,
      hintText: label == 'Confirm password'
          ? 'Enter your password'
          : 'Enter your ${label.toLowerCase()}',
      hintStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: small ? 12 : 14,
        color: const Color(0xFFB8C5E6),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: small ? 12 : 20,
        vertical: small ? 9 : 13.5,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.white, width: 1.5),
      ),
      suffixIconConstraints: const BoxConstraints(minHeight: 40, minWidth: 40),
      suffixIcon: secret
          ? IconButton(
              onPressed: () => setState(() => hidden = !hidden),
              icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
                color: const Color(0xFFB8C5E6),
              ),
            )
          : null,
    ),
    validator: (v) => validate(label, v),
  );
  Widget field(
    String label,
    TextEditingController controller, {
    bool secret = false,
    double bottom = 20,
  }) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Roboto', fontSize: 16)),
        const SizedBox(height: 5),
        input(label, controller, secret: secret),
      ],
    ),
  );
  Widget action(
    String text,
    VoidCallback onTap, {
    double? width,
    double height = 47,
  }) => SizedBox(
    width: width ?? double.infinity,
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        minimumSize: Size(0, height),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: height <= 33 ? 11 : 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );

  @override
  Widget build(BuildContext context) => Theme(
    data: sfuTheme.copyWith(
      textTheme: sfuTheme.textTheme.apply(fontFamily: 'Roboto'),
    ),
    child: Scaffold(
      backgroundColor: const Color(0xFF223E94),
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _AuthWave())),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 412),
                      child: credentials(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget credentials() => Padding(
    padding: const EdgeInsets.fromLTRB(36, 76, 36, 28),
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'i',
                  style: TextStyle(color: Color(0xFF091837)),
                ),
                TextSpan(text: 'Serve'),
              ],
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 42,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.7,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            signup ? 'Lead. Connect. Achieve.' : 'Level Up Your Campus Journey',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Roboto', fontSize: 15),
          ),
          const SizedBox(height: 7),
          const Text(
            'Designed to simplify student participation,\ncommunication, and campus engagement.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFFB8C5E6),
              fontSize: 13,
              height: 2.25,
            ),
          ),
          SizedBox(height: signup ? 37 : 105),
          Text(
            signup ? 'Create your\nAccount' : 'Welcome\nBack',
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.12,
              letterSpacing: -1.5,
            ),
          ),
          SizedBox(height: signup ? 14 : 27),
          field('Email', email),
          if (signup) field('Username', username),
          field('Password', password, secret: true, bottom: signup ? 20 : 0),
          if (signup)
            field('Confirm password', confirm, secret: true, bottom: 14),
          if (!signup) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      child: Checkbox(
                        value: remember,
                        onChanged: (v) => setState(() => remember = v!),
                        side: const BorderSide(color: Colors.white),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text('Remember me', style: TextStyle(fontSize: 12)),
                  ],
                ),
                TextButton(
                  onPressed: () => notice(
                    context,
                    'Password recovery requires a connected account service.',
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Forgot Password',
                    style: TextStyle(fontSize: 12, fontFamily: 'Roboto'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
          action(signup ? 'Create Account' : 'Log in', () {
            if (form.currentState!.validate()) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const Portal()),
              );
            }
          }),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Or',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => notice(
              context,
              'Google sign-in requires account services. Use the email form for this preview.',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white),
              minimumSize: const Size(0, 47),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: Image.asset('assets/ui/google.png', width: 20, height: 20),
            label: const Text(
              'Sign in with Google',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                signup ? 'Already have an Account?' : 'Don’t have an Account?',
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  signup = !signup;
                  form.currentState?.reset();
                }),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  signup ? 'Login' : 'Sign up',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: orange,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _AuthWave extends CustomPainter {
  const _AuthWave();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 412, size.height / 917);
    final path = Path()
      ..moveTo(0, 114)
      ..cubicTo(116, 132, 250, 191, 200, 335)
      ..cubicTo(159, 438, 78, 555, 94, 685)
      ..cubicTo(100, 799, 217, 823, 412, 799)
      ..lineTo(412, 917)
      ..lineTo(0, 917)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF173287));
  }

  @override
  bool shouldRepaint(covariant _AuthWave oldDelegate) => false;
}
