import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _loading = true;
  bool _isLogged = false;
  String? _savedLogin;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isLogged = prefs.getBool('isLogged') ?? false;
    final String? login = prefs.getString('login');

    setState(() {
      _isLogged = isLogged && login != null && login.isNotEmpty;
      _savedLogin = login;
      _loading = false;
    });
  }

  Future<void> _loginUser(String login, String password) async {
    if (login.isEmpty || password.isEmpty) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogged', true);
    await prefs.setString('login', login);

    setState(() {
      _isLogged = true;
      _savedLogin = login;
    });
  }

  Future<void> _logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogged', false);
    await prefs.remove('login');

    setState(() {
      _isLogged = false;
      _savedLogin = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:
          _isLogged && _savedLogin != null
              ? WelcomeScreen(login: _savedLogin!, onLogout: _logoutUser)
              : LoginScreen(onLogin: _loginUser),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final Future<void> Function(String login, String password) onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController loginController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _clearFields() {
    setState(() {
      loginController.clear();
      passwordController.clear();
    });
  }

  Future<void> _handleLogin() async {
    final login = loginController.text.trim();
    final password = passwordController.text;

    if (login.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Uzupełnij login i hasło')));
      return;
    }

    await widget.onLogin(login, password);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ekran logowania')),
      body: Center(
        child: SizedBox(
          width: 350,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Logowanie użytkownika',
                  style: TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: loginController,
                  decoration: const InputDecoration(
                    labelText: 'Login',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Hasło',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _handleLogin,
                      child: const Text('Zaloguj'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: _clearFields,
                      child: const Text('Wyczyść'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  final String login;
  final Future<void> Function() onLogout;

  const WelcomeScreen({super.key, required this.login, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel użytkownika')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Cześć, $login', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onLogout, child: const Text('Wyloguj')),
          ],
        ),
      ),
    );
  }
}
