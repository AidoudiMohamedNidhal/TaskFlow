import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api.dart';

class LoginScreen extends StatefulWidget {
  final Api api;
  final SharedPreferences prefs;
  final void Function(Map<String, dynamic>) onLogin;
  const LoginScreen({
    super.key,
    required this.api,
    required this.prefs,
    required this.onLogin,
  });
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool register = false, busy = false, obscure = true;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final data = await widget.api
          .request('POST', '/auth/${register ? 'register' : 'login'}', {
            'email': email.text.trim(),
            'password': password.text,
            if (register) 'name': name.text.trim(),
          });
      if (!mounted) return;
      widget.api.token = data['token'];
      widget.onLogin(Map<String, dynamic>.from(data['user']));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> settings() async {
    final rest = TextEditingController(text: widget.api.restUrl),
        soap = TextEditingController(text: widget.api.soapUrl);
    final configForm = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Connexion aux services'),
        content: SingleChildScrollView(
          child: Form(
            key: configForm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Émulateur Android : 10.0.2.2\nTéléphone : adresse IP du PC sur le même Wi-Fi.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: rest,
                  decoration: const InputDecoration(labelText: 'URL REST'),
                  validator: validUrl,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: soap,
                  decoration: const InputDecoration(labelText: 'URL SOAP'),
                  validator: validUrl,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (configForm.currentState!.validate()) Navigator.pop(c, true);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved == true) {
      widget.api.restUrl = rest.text.trim().replaceAll(RegExp(r'/+$'), '');
      widget.api.soapUrl = soap.text.trim();
      await widget.prefs.setString('restUrl', widget.api.restUrl);
      await widget.prefs.setString('soapUrl', widget.api.soapUrl);
    }
    // Dialog's closing animation may still refer to these controllers; let it finish.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    rest.dispose();
    soap.dispose();
  }

  String? validUrl(String? text) {
    final u = Uri.tryParse(text?.trim() ?? '');
    return u != null &&
            ['http', 'https'].contains(u.scheme) &&
            u.host.isNotEmpty
        ? null
        : 'Adresse HTTP(S) valide requise';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: busy ? null : settings,
                      icon: const Icon(Icons.dns_outlined),
                      tooltip: 'Configurer les serveurs',
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.done_all_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'TaskFlow',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Des idées aux actions.\nOrganisez votre journée, une tâche à la fois.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    register ? 'Créer mon compte' : 'Heureux de vous retrouver',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  if (register) ...[
                    TextFormField(
                      controller: name,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'Nom',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Votre nom est requis' : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                    validator: (v) =>
                        v != null &&
                            RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(v.trim())
                        ? null
                        : 'Email invalide',
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: password,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (v) => v == null || v.length < 8 || v.length > 64
                        ? 'Entre 8 et 64 caractères'
                        : null,
                    onFieldSubmitted: (_) {
                      if (!busy) submit();
                    },
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(register ? 'Créer mon compte' : 'Se connecter'),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                            register = !register;
                            error = null;
                          }),
                    child: Text(
                      register
                          ? 'Déjà inscrit ? Se connecter'
                          : 'Nouveau ? Créer un compte',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
