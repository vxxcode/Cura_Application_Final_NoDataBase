import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

/// Shared frame so every auth screen is centred, scrollable and the same width.
class _AuthFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Widget> children;
  const _AuthFrame({
    required this.title,
    required this.icon,
    required this.children,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    // Signed-out screens always use the light theme.
    return Theme(
      data: buildTheme(Brightness.light),
      child: Scaffold(
        backgroundColor: Cura.mint,
        appBar: AppBar(),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Cura.tealDark,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(title,
                        style: serif(size: 32, color: Cura.ink, height: 1.1)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 8),
                      Text(subtitle!,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: Color(0xFF5A6B62))),
                    ],
                    const SizedBox(height: 24),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String? text;
  const _ErrorText(this.text);

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline,
              size: 18, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- login

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  String? _error;
  final String? _notice = store.notice;

  @override
  void initState() {
    super.initState();
    store.notice = null;
  }

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (_user.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Enter your username and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final res = await store.login(_user.text, _pass.text);
    if (!mounted) return; // signed in directly: the store swapped the screen
    setState(() => _busy = false);
    if (res.error != null) {
      setState(() => _error = res.error);
      return;
    }
    final otp = res.otp;
    if (otp != null) {
      _pass.clear();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            start: otp,
            title: 'Verify it\u2019s you',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      title: 'Welcome back',
      subtitle: 'Sign in to keep giving preloved items a purpose.',
      icon: Icons.lock_open,
      children: [
        if (_notice != null)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Cura.yellow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 18, color: Cura.tealDark),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_notice!,
                      style: const TextStyle(color: Cura.tealDark)),
                ),
              ],
            ),
          ),
        TextField(
          controller: _user,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.username],
          decoration: const InputDecoration(
            labelText: 'Username',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pass,
          obscureText: _hide,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _login(),
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _hide ? 'Show password' : 'Hide password',
              icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen())),
            child: const Text('Forgot password?'),
          ),
        ),
        _ErrorText(_error),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _busy ? null : _login,
          child: _busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5))
              : const Text('Sign in'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const RegisterScreen())),
          child: const Text('Create an account'),
        ),
        const SizedBox(height: 18),
        const Text(
          'Demo logins\nMember: demo / Demo@1234\nAdmin: admin / Admin@1234\nA 6-digit code arrives as a phone notification.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF5A6B62)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- register

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _user = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  bool _agree = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _user.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    if (!_agree) {
      setState(() => _error = 'Please accept the Terms and Privacy Policy.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final res = await store.beginRegister(
      fullName: _name.text,
      username: _user.text,
      phone: _phone.text,
      password: _pass.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.error != null) {
      setState(() => _error = res.error);
      return;
    }
    final otp = res.otp;
    if (otp != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(start: otp, title: 'Confirm your number'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      title: 'Create your account',
      subtitle:
          'Join Cura and turn what you no longer need into support for a cause.',
      icon: Icons.eco,
      children: [
        Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                maxLength: 60,
                decoration: const InputDecoration(
                    labelText: 'Full name', counterText: ''),
                validator: (v) => sanitize(v ?? '').length < 2
                    ? 'Enter your full name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _user,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                maxLength: 20,
                decoration: const InputDecoration(
                    labelText: 'Username', counterText: ''),
                validator: (v) =>
                    RegExp(r'^[A-Za-z0-9_.]{3,20}$').hasMatch((v ?? '').trim())
                        ? null
                        : '3-20 letters, numbers, dots or underscores',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  hintText: '09XXXXXXXXX',
                  prefixIcon: Icon(Icons.phone_android),
                ),
                validator: (v) => normalizePhone(v ?? '') == null
                    ? 'Use a PH mobile number (09XXXXXXXXX)'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pass,
                obscureText: _hide,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    tooltip: _hide ? 'Show password' : 'Hide password',
                    icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: (v) => passwordIssue(v ?? ''),
              ),
              PasswordMeter(password: _pass.text),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirm,
                obscureText: _hide,
                autocorrect: false,
                enableSuggestions: false,
                decoration:
                    const InputDecoration(labelText: 'Confirm password'),
                validator: (v) =>
                    v != _pass.text ? 'Passwords do not match' : null,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _agree,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (v) => setState(() => _agree = v ?? false),
                title: const Text(
                    'I agree to the Terms of Use and Privacy Policy',
                    style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ),
        _ErrorText(_error),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5))
              : const Text('Send verification code'),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const LoginScreen())),
          child: const Text('I already have an account'),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------------- OTP

class OtpScreen extends StatefulWidget {
  final OtpStart start;
  final String title;
  const OtpScreen({super.key, required this.start, required this.title});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  late OtpStart _start = widget.start;
  final _code = TextEditingController();
  Timer? _timer;
  String? _error;
  bool _busy = false;
  int _wait = 0;

  @override
  void initState() {
    super.initState();
    _wait = store.resendWait(_start.id);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final w = store.resendWait(_start.id);
      if (mounted && w != _wait) setState(() => _wait = w);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFallback());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _maybeFallback() {
    final c = _start.fallbackCode;
    if (c == null || !mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Demo mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Notifications are off or unavailable, so the code is shown here. A live app would send it by SMS.'),
            const SizedBox(height: 14),
            Center(
              child: SelectableText(c,
                  style: const TextStyle(
                      fontSize: 32,
                      letterSpacing: 8,
                      fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  void _verify() {
    if (_busy) return;
    final text = _code.text.trim();
    if (text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    final out = store.verifyOtp(_start.id, text);
    if (out.error != null) {
      setState(() => _error = out.error);
      _code.clear();
      return;
    }
    final token = out.resetToken;
    if (token != null) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => SetNewPasswordScreen(token: token)));
    }
    // Login and register: the store signs in and clears this screen itself.
  }

  Future<void> _resend() async {
    setState(() => _busy = true);
    final s = await store.resendOtp(_start.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (s == null) {
        _error = 'Could not send another code. Please start again.';
      } else {
        _start = s;
        _error = null;
        _wait = store.resendWait(s.id);
      }
    });
    if (s != null) _maybeFallback();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      title: widget.title,
      subtitle:
          'Enter the 6-digit code we sent to ${_start.maskedPhone}. Check your notifications. It expires in 5 minutes.',
      icon: Icons.sms_outlined,
      children: [
        TextField(
          controller: _code,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
              fontSize: 30, letterSpacing: 14, fontWeight: FontWeight.w800),
          decoration:
              const InputDecoration(counterText: '', hintText: '••••••'),
          onChanged: (v) {
            if (_error != null) setState(() => _error = null);
            if (v.length == 6) _verify();
          },
        ),
        _ErrorText(_error),
        const SizedBox(height: 16),
        FilledButton(onPressed: _verify, child: const Text('Verify')),
        const SizedBox(height: 6),
        TextButton(
          onPressed: (_wait > 0 || _busy) ? null : _resend,
          child: Text(_wait > 0 ? 'Resend code in ${_wait}s' : 'Resend code'),
        ),
        const SizedBox(height: 10),
        const Text(
          'Never share this code. Cura staff will never ask for it.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Color(0xFF5A6B62)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------- password reset

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _user = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    if (_user.text.trim().isEmpty) {
      setState(() => _error = 'Enter your username.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final start = await store.beginReset(_user.text);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (_) =>
              OtpScreen(start: start, title: 'Reset your password')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      title: 'Forgot password?',
      subtitle:
          'Enter your username. If it matches an account, we will send a 6-digit code to its mobile number.',
      icon: Icons.key,
      children: [
        TextField(
          controller: _user,
          autocorrect: false,
          onSubmitted: (_) => _send(),
          decoration: const InputDecoration(
              labelText: 'Username', prefixIcon: Icon(Icons.person_outline)),
        ),
        _ErrorText(_error),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _send,
          child: const Text('Send code'),
        ),
      ],
    );
  }
}

class SetNewPasswordScreen extends StatefulWidget {
  final String token;
  const SetNewPasswordScreen({super.key, required this.token});

  @override
  State<SetNewPasswordScreen> createState() => _SetNewPasswordScreenState();
}

class _SetNewPasswordScreenState extends State<SetNewPasswordScreen> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    if (_pass.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    final err = store.completeReset(widget.token, _pass.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.popUntil(context, (r) => r.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('Password updated. Please sign in.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      title: 'Choose a new password',
      icon: Icons.lock_reset,
      children: [
        TextField(
          controller: _pass,
          obscureText: _hide,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            labelText: 'New password',
            suffixIcon: IconButton(
              icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ),
        ),
        PasswordMeter(password: _pass.text),
        const SizedBox(height: 12),
        TextField(
          controller: _confirm,
          obscureText: _hide,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(labelText: 'Confirm new password'),
        ),
        _ErrorText(_error),
        const SizedBox(height: 16),
        FilledButton(onPressed: _save, child: const Text('Save password')),
      ],
    );
  }
}
