import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'main_screen.dart';

class AuthScreen extends StatefulWidget {
  final bool isLogin;
  const AuthScreen({super.key, required this.isLogin});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();

  // Controllers
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  DateTime? _birthDate;
  String? _country;

  bool _loading = false;
  String? _error;

  // =====================
  // SUBMIT
  // =====================
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!widget.isLogin && (_birthDate == null || _country == null)) {
      setState(() {
        _error = "Veuillez compléter tous les champs obligatoires.";
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (widget.isLogin) {
        await _auth.login(
          _emailCtrl.text.trim(),
          _passwordCtrl.text,
        );
      } else {
        await _auth.register(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          firstName: _firstNameCtrl.text.trim(),
          lastName: _lastNameCtrl.text.trim(),
          birthDate: _birthDate!,
          country: _country!,
          phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MainScreen(isGuest: false),
        ),
      );
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll("Exception: ", "");
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  // =====================
  // UI
  // =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.isLogin ? 'Connexion' : 'Créer un compte'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                if (!widget.isLogin) ...[
                  _field(_firstNameCtrl, "Prénom"),
                  _space(),
                  _field(_lastNameCtrl, "Nom"),
                  _space(),
                  _birthDatePicker(),
                  _space(),
                  _countryDropdown(),
                  _space(),
                  _field(_phoneCtrl, "Téléphone (optionnel)",
                      required: false),
                  _space(height: 24),
                ],

                _field(_emailCtrl, "Email", email: true),
                _space(),
                _field(_passwordCtrl, "Mot de passe",
                    password: true),
                _space(height: 24),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  ),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: Text(
                      _loading
                          ? 'Veuillez patienter...'
                          : widget.isLogin
                          ? 'Se connecter'
                          : 'Créer mon compte',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================
  // WIDGETS
  // =====================
  Widget _field(
      TextEditingController ctrl,
      String label, {
        bool password = false,
        bool email = false,
        bool required = true,
      }) {
    return TextFormField(
      controller: ctrl,
      obscureText: password,
      keyboardType:
      email ? TextInputType.emailAddress : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
      ),
      validator: (v) {
        if (required && (v == null || v.isEmpty)) {
          return "Champ obligatoire";
        }
        if (email && v != null && !v.contains('@')) {
          return "Email invalide";
        }
        if (password && v != null && v.length < 6) {
          return "Minimum 6 caractères";
        }
        return null;
      },
    );
  }

  Widget _birthDatePicker() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        _birthDate == null
            ? "Date de naissance *"
            : _birthDate!.toLocal().toString().split(' ')[0],
        style: const TextStyle(color: Colors.white),
      ),
      trailing:
      const Icon(Icons.calendar_today, color: Colors.white70),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
          initialDate: DateTime(2000),
        );
        if (picked != null) {
          setState(() => _birthDate = picked);
        }
      },
    );
  }

  Widget _countryDropdown() {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.black,
      decoration: const InputDecoration(
        labelText: "Pays",
        labelStyle: TextStyle(color: Colors.white70),
      ),
      items: const [
        'Belgique',
        'France',
        'Maroc',
        'Canada',
        'Suisse',
      ]
          .map(
            (c) => DropdownMenuItem(
          value: c,
          child: Text(c,
              style: const TextStyle(color: Colors.white)),
        ),
      )
          .toList(),
      onChanged: (v) => _country = v,
      validator: (v) => v == null ? "Champ obligatoire" : null,
    );
  }

  Widget _space({double height = 16}) =>
      SizedBox(height: height);
}
