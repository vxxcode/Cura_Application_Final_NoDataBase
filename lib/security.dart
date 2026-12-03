import 'package:material_ui/material_ui.dart';

import 'notifier.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final u = store.user;
        final admin = store.isAdmin;
        return Scaffold(
          appBar: AppBar(title: const Text('Security')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SwitchListTile(
                  secondary: const Icon(Icons.verified_user, color: Cura.teal),
                  title: const Text('Two-step verification'),
                  subtitle: Text(admin
                      ? 'Always on for admin accounts.'
                      : 'Ask for a one-time code every time you sign in.'),
                  value: admin ? true : (u?.twoFactor ?? true),
                  onChanged: admin ? null : store.setTwoFactor,
                ),
              ),
              const SizedBox(height: 10),
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const _ChangePasswordSheet(),
                ),
                child: const ListTile(
                  leading: Icon(Icons.password, color: Cura.teal),
                  title: Text('Change password'),
                  trailing: Icon(Icons.chevron_right),
                ),
              ),
              const SizedBox(height: 10),
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onTap: () async {
                  final ok = await Notifier.requestPermission();
                  if (context.mounted) {
                    snack(
                        context,
                        ok
                            ? 'Notifications are on.'
                            : 'Notifications are blocked. Turn them on in your phone settings.');
                  }
                },
                child: const ListTile(
                  leading: Icon(Icons.notifications_active, color: Cura.teal),
                  title: Text('Allow notifications'),
                  subtitle: Text('Needed to receive verification codes and order updates.'),
                ),
              ),
              const SectionTitle('How Cura protects your account'),
              const CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Point('Passwords are salted and hashed (PBKDF2), never stored as text.'),
                    _Point('Accounts lock for 5 minutes after 5 wrong passwords.'),
                    _Point('One-time codes expire in 5 minutes and allow 5 tries.'),
                    _Point('You are signed out after 10 minutes of inactivity.'),
                    _Point('Your theme and data reset when you sign out.'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Point extends StatelessWidget {
  final String text;
  const _Point(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle, size: 16, color: Cura.teal),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    if (_next.text != _confirm.text) {
      setState(() => _error = 'New passwords do not match.');
      return;
    }
    final err = store.changePassword(_current.text, _next.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Password updated.')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Change password', style: serif(size: 22)),
            const SizedBox(height: 14),
            TextField(
              controller: _current,
              obscureText: _hide,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _next,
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
            PasswordMeter(password: _next.text),
            const SizedBox(height: 12),
            TextField(
              controller: _confirm,
              obscureText: _hide,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Confirm new password'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Update password')),
          ],
        ),
      ),
    );
  }
}
