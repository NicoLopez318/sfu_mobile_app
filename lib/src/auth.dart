import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'model.dart';
import 'portal.dart';
import 'style.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.state});
  final AppState? state;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      username = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool signup = false, hidden = true, remember = false, busy = false;
  String? _error;
  SharedPreferences? _prefs;

  static const _rememberKey = 'remember_me';
  static const _rememberedEmailKey = 'remembered_email';

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    _prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      remember = _prefs?.getBool(_rememberKey) ?? false;
      final saved = _prefs?.getString(_rememberedEmailKey);
      if (saved != null && saved.isNotEmpty) {
        email.text = saved;
      }
    });
  }

  Future<void> _saveRememberMe() async {
    if (_prefs == null) return;
    await _prefs?.setBool(_rememberKey, remember);
    if (remember) {
      await _prefs?.setString(_rememberedEmailKey, email.text.trim());
    } else {
      await _prefs?.remove(_rememberedEmailKey);
    }
  }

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
    VoidCallback? onTap, {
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

  Future<void> _submit() async {
    if (!form.currentState!.validate()) return;

    setState(() {
      busy = true;
      _error = null;
    });

    if (signup) {
      final result = await api.register(
        email: email.text.trim(),
        username: username.text.trim(),
        password: password.text,
      );

      if (!mounted) return;
      setState(() => busy = false);

      if (result.signedIn || result.challengeRequired) {
        await _saveRememberMe();
        if (result.challengeRequired) {
          await _verifyChallenge();
        } else if (!result.emailVerified) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => AuthPage(state: widget.state!),
            ),
          );
        } else {
          _openApp();
        }
        return;
      }

      setState(() {
        _error = result.error ?? 'Unable to create account. Please try again.';
      });
      return;
    }

    final result = await api.login(
      login: email.text.trim(),
      password: password.text,
      remember: remember,
    );

    if (!mounted) return;

    if (result.challengeRequired) {
      setState(() => busy = false);
      await _verifyChallenge();
      return;
    }

    if (result.signedIn) {
      await _saveRememberMe();
      await widget.state?.load();
      if (!mounted) return;
      if (widget.state?.profile?.emailVerified == true) {
        _openApp();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => AuthPage(state: widget.state!),
          ),
        );
        return;
      }
      _openApp();
      return;
    }

    setState(() {
      busy = false;
      _error = result.error ?? 'Unable to sign in. Please try again.';
    });
  }

  void _openApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => Portal(state: widget.state!),
      ),
    );
  }

  Future<void> _verifyChallenge() async {
    final code = TextEditingController();
    final form = GlobalKey<FormState>();
    String? dialogError;
    bool sending = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Two-factor authentication'),
          content: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Enter the 6-digit sign-in code sent to your email.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: code,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(labelText: 'Code'),
                  validator: (value) {
                    if ((value ?? '').trim().length != 6) {
                      return 'Enter the 6-digit code';
                    }
                    return null;
                  },
                ),
                if (dialogError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      dialogError!,
                      style: const TextStyle(color: Color(0xFFFF6A6A)),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      setDialogState(() {
                        sending = true;
                        dialogError = null;
                      });
                      final result = await api.challenge(code.text.trim());
                      if (!dialogContext.mounted) return;
                      if (result.signedIn) {
                        Navigator.pop(dialogContext);
                        await _saveRememberMe();
                        if (!result.emailVerified) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => AuthPage(state: widget.state!),
                            ),
                          );
                          return;
                        }
                        _openApp();
                      } else {
                        setDialogState(() {
                          sending = false;
                          dialogError =
                              result.error ?? 'Incorrect or expired code.';
                        });
                      }
                    },
              child: sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Verify'),
            ),
          ],
        ),
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 300));
    code.dispose();
  }

  Future<void> _forgotPassword() async {
    final emailCtrl = TextEditingController(text: email.text);
    final formKey = GlobalKey<FormState>();
    String? dialogError;
    bool sending = false;
    bool sent = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Forgot password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!sent) ...[
                  const Text(
                    'A reset link will be sent to your email address.',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email is required';
                      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())) return 'Enter a valid email';
                      return null;
                    },
                  ),
                ] else ...[
                  const Text(
                    'If an account exists for this email, a password reset link has been sent.',
                    textAlign: TextAlign.center,
                  ),
                ],
                if (dialogError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      dialogError!,
                      style: const TextStyle(color: Color(0xFFFF6A6A)),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            if (!sent)
              TextButton(
                onPressed: sending ? null : () => Navigator.pop(dialogContext),
                child: const Text('Close'),
              ),
            if (sent)
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Done'),
              ),
            if (!sent)
              FilledButton(
                onPressed: sending
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() {
                          sending = true;
                          dialogError = null;
                        });
                        final result = await api.forgotPassword(
                          email: emailCtrl.text.trim(),
                        );
                        if (!dialogContext.mounted) return;
                        setDialogState(() => sending = false);
                        if (result.ok) {
                          setDialogState(() => sent = true);
                        } else {
                          setDialogState(() {
                            dialogError = result.error ?? 'Unable to send reset link.';
                          });
                        }
                      },
                child: sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Send'),
              ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    emailCtrl.dispose();
  }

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
                  onPressed: busy ? null : _forgotPassword,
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
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                _error!,
                style: const TextStyle(
                  color: Color(0xFFFF6A6A),
                  fontSize: 12,
                  fontFamily: 'Roboto',
                ),
                textAlign: TextAlign.center,
              ),
            ),
          action(signup ? 'Create Account' : 'Log in', busy ? null : () { _submit(); }),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Or',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : () => notice(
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
