import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class CalendarEntry {
  final String klient;
  final String telefon;
  final String marka;
  final String silnik;
  final String nadwozie;
  final String opis;
  final String usluga;
  final String dataDodania;
  final String dataWykonania;
  final String status;

  CalendarEntry({
    required this.klient,
    required this.telefon,
    required this.marka,
    required this.silnik,
    required this.nadwozie,
    required this.opis,
    required this.usluga,
    required this.dataDodania,
    required this.dataWykonania,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'klient': klient,
      'telefon': telefon,
      'marka': marka,
      'silnik': silnik,
      'nadwozie': nadwozie,
      'opis': opis,
      'usluga': usluga,
      'dataDodania': dataDodania,
      'dataWykonania': dataWykonania,
      'status': status,
    };
  }

  factory CalendarEntry.fromJson(Map<String, dynamic> json) {
    return CalendarEntry(
      klient: json['klient'] ?? '',
      telefon: json['telefon'] ?? '',
      marka: json['marka'] ?? '',
      silnik: json['silnik'] ?? '',
      nadwozie: json['nadwozie'] ?? '',
      opis: json['opis'] ?? '',
      usluga: json['usluga'] ?? '',
      dataDodania: json['dataDodania'] ?? '',
      dataWykonania: json['dataWykonania'] ?? '',
      status: json['status'] ?? '',
    );
  }
}

class ClientEntry {
  final String klient;
  final String telefon;
  final String marka;
  final String silnik;
  final String nadwozie;
  final String opis;

  ClientEntry({
    required this.klient,
    required this.telefon,
    required this.marka,
    required this.silnik,
    required this.nadwozie,
    required this.opis,
  });

  Map<String, dynamic> toJson() {
    return {
      'klient': klient,
      'telefon': telefon,
      'marka': marka,
      'silnik': silnik,
      'nadwozie': nadwozie,
      'opis': opis,
    };
  }

  factory ClientEntry.fromJson(Map<String, dynamic> json) {
    return ClientEntry(
      klient: json['klient'] ?? '',
      telefon: json['telefon'] ?? '',
      marka: json['marka'] ?? '',
      silnik: json['silnik'] ?? '',
      nadwozie: json['nadwozie'] ?? '',
      opis: json['opis'] ?? '',
    );
  }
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

  Future<bool> _loginUser(String login, String password) async {
    const String validLogin = 'krystian';
    const String validPassword = 'test1';

    if (login != validLogin || password != validPassword) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogged', true);
    await prefs.setString('login', login);

    setState(() {
      _isLogged = true;
      _savedLogin = login;
    });

    return true;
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
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:
          _isLogged && _savedLogin != null
              ? HomeShell(login: _savedLogin!, onLogout: _logoutUser)
              : LoginScreen(onLogin: _loginUser),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final Future<bool> Function(String login, String password) onLogin;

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

    final bool success = await widget.onLogin(login, password);

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nieprawidłowy login lub hasło')),
      );
    }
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

class HomeShell extends StatefulWidget {
  final String login;
  final Future<void> Function() onLogout;

  const HomeShell({super.key, required this.login, required this.onLogout});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(login: widget.login, onLogout: widget.onLogout),
      const CalendarScreen(),
      const ClientsScreen(),
      const ServicesScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Start',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Kalendarz',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Klienci',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build),
            label: 'Usługi',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String login;
  final Future<void> Function() onLogout;

  const HomeScreen({super.key, required this.login, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController opisController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOpisPracownika();
  }

  @override
  void dispose() {
    opisController.dispose();
    super.dispose();
  }

  Future<void> _loadOpisPracownika() async {
    final prefs = await SharedPreferences.getInstance();
    final savedOpis = prefs.getString('opisPracownika') ?? '';

    setState(() {
      opisController.text = savedOpis;
      isLoading = false;
    });
  }

  Future<void> _saveOpisPracownika() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('opisPracownika', opisController.text.trim());

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Zapisano opis pracownika')));
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Panel użytkownika')),
      body: Center(
        child: SizedBox(
          width: 500,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Cześć, ${widget.login}',
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: opisController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Opis pracownika',
                    hintText: 'Wpisz coś o sobie, np. czym się zajmujesz...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _saveOpisPracownika,
                      icon: const Icon(Icons.save),
                      label: const Text('Zapisz opis'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: widget.onLogout,
                      child: const Text('Wyloguj'),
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

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final TextEditingController telefonController = TextEditingController();
  final TextEditingController markaController = TextEditingController();
  final TextEditingController silnikController = TextEditingController();
  final TextEditingController nadwozieController = TextEditingController();
  final TextEditingController opisController = TextEditingController();
  final TextEditingController uslugaController = TextEditingController();

  List<CalendarEntry> entries = [];
  List<ClientEntry> clients = [];
  bool isLoading = true;
  String? selectedClientName;
  String? selectedStatus;
  DateTime? selectedServiceDate;

  final List<String> statusy = [
    'Oczekuje',
    'W trakcie',
    'Zakończono',
    'Anulowano',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    telefonController.dispose();
    markaController.dispose();
    silnikController.dispose();
    nadwozieController.dispose();
    opisController.dispose();
    uslugaController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> savedEntries =
        prefs.getStringList('calendarEntries') ?? [];
    final List<String> savedClients = prefs.getStringList('clients') ?? [];

    setState(() {
      entries =
          savedEntries
              .map((item) => CalendarEntry.fromJson(jsonDecode(item)))
              .toList();

      clients =
          savedClients
              .map((item) => ClientEntry.fromJson(jsonDecode(item)))
              .toList();

      isLoading = false;
    });
  }

  Future<void> _refreshClients() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedClients = prefs.getStringList('clients') ?? [];

    setState(() {
      clients =
          savedClients
              .map((item) => ClientEntry.fromJson(jsonDecode(item)))
              .toList();

      if (selectedClientName != null &&
          !clients.any((client) => client.klient == selectedClientName)) {
        selectedClientName = null;
        telefonController.clear();
        markaController.clear();
        silnikController.clear();
        nadwozieController.clear();
        opisController.clear();
      }
    });
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encodedEntries =
        entries.map((entry) => jsonEncode(entry.toJson())).toList();

    await prefs.setStringList('calendarEntries', encodedEntries);
  }

  void _fillClientData(ClientEntry client) {
    telefonController.text = client.telefon;
    markaController.text = client.marka;
    silnikController.text = client.silnik;
    nadwozieController.text = client.nadwozie;
    opisController.text = client.opis;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day-$month-$year';
  }

  DateTime _parseDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) {
      return DateTime(2100);
    }
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  Future<void> _pickServiceDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedServiceDate ?? now,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedServiceDate = picked;
      });
    }
  }

  Future<void> _addEntry() async {
    if (selectedClientName == null || selectedClientName!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Wybierz klienta z bazy')));
      return;
    }

    if (selectedServiceDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wybierz datę wykonania usługi')),
      );
      return;
    }

    if (selectedStatus == null || selectedStatus!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Wybierz status usługi')));
      return;
    }

    final selectedClient = clients.firstWhere(
      (client) => client.klient == selectedClientName,
    );

    final usluga = uslugaController.text.trim();

    if (usluga.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Uzupełnij pole usługa')));
      return;
    }

    final newEntry = CalendarEntry(
      klient: selectedClient.klient,
      telefon: selectedClient.telefon,
      marka: selectedClient.marka,
      silnik: selectedClient.silnik,
      nadwozie: selectedClient.nadwozie,
      opis: selectedClient.opis,
      usluga: usluga,
      dataDodania: DateTime.now().toString(),
      dataWykonania: _formatDate(selectedServiceDate!),
      status: selectedStatus!,
    );

    setState(() {
      entries.add(newEntry);
      uslugaController.clear();
      selectedStatus = null;
      selectedServiceDate = null;
    });

    await _saveEntries();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Dodano wpis do kalendarza')));
  }

  Future<void> _removeEntry(int index) async {
    setState(() {
      entries.removeAt(index);
    });
    await _saveEntries();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final sortedEntries = [...entries];
    sortedEntries.sort(
      (a, b) =>
          _parseDate(a.dataWykonania).compareTo(_parseDate(b.dataWykonania)),
    );

    final String? dropdownClientValue =
        clients.any((client) => client.klient == selectedClientName)
            ? selectedClientName
            : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalendarz usług'),
        actions: [
          IconButton(
            onPressed: _refreshClients,
            icon: const Icon(Icons.refresh),
            tooltip: 'Odśwież klientów',
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      value: dropdownClientValue,
                      decoration: const InputDecoration(
                        labelText: 'Klient z bazy',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          clients.map((client) {
                            return DropdownMenuItem<String>(
                              value: client.klient,
                              child: Text(client.klient),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedClientName = value;
                        });

                        if (value != null) {
                          final selectedClient = clients.firstWhere(
                            (client) => client.klient == value,
                          );
                          _fillClientData(selectedClient);
                        }
                      },
                    ),
                  ),
                  _buildTextField(
                    controller: telefonController,
                    label: 'Numer telefonu',
                    enabled: false,
                  ),
                  _buildTextField(
                    controller: markaController,
                    label: 'Marka samochodu',
                    enabled: false,
                  ),
                  _buildTextField(
                    controller: silnikController,
                    label: 'Silnik',
                    enabled: false,
                  ),
                  _buildTextField(
                    controller: nadwozieController,
                    label: 'Nadwozie',
                    enabled: false,
                  ),
                  _buildTextField(
                    controller: opisController,
                    label: 'Opis samochodu',
                    maxLines: 3,
                    enabled: false,
                  ),
                  _buildTextField(
                    controller: uslugaController,
                    label: 'Usługa',
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: _pickServiceDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data wykonania usługi',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          selectedServiceDate == null
                              ? 'Wybierz datę'
                              : _formatDate(selectedServiceDate!),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status usługi',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          statusy.map((status) {
                            return DropdownMenuItem<String>(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStatus = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: clients.isEmpty ? null : _addEntry,
                    icon: const Icon(Icons.add),
                    label: const Text('Dodaj wpis'),
                  ),
                  if (clients.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        'Najpierw dodaj klienta w zakładce Klienci',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child:
                sortedEntries.isEmpty
                    ? const Center(child: Text('Brak wpisów w kalendarzu'))
                    : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: sortedEntries.length,
                      itemBuilder: (context, index) {
                        final entry = sortedEntries[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text('${entry.klient} - ${entry.usluga}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Data wykonania: ${entry.dataWykonania}'),
                                Text('Status: ${entry.status}'),
                                Text('Telefon: ${entry.telefon}'),
                                Text('Marka: ${entry.marka}'),
                                Text('Silnik: ${entry.silnik}'),
                                Text('Nadwozie: ${entry.nadwozie}'),
                                Text('Opis: ${entry.opis}'),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                final originalIndex = entries.indexOf(entry);
                                if (originalIndex != -1) {
                                  _removeEntry(originalIndex);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final TextEditingController klientController = TextEditingController();
  final TextEditingController telefonController = TextEditingController();
  final TextEditingController markaController = TextEditingController();
  final TextEditingController silnikController = TextEditingController();
  final TextEditingController nadwozieController = TextEditingController();
  final TextEditingController opisController = TextEditingController();

  List<ClientEntry> clients = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  @override
  void dispose() {
    klientController.dispose();
    telefonController.dispose();
    markaController.dispose();
    silnikController.dispose();
    nadwozieController.dispose();
    opisController.dispose();
    super.dispose();
  }

  Future<void> _loadClients() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedClients = prefs.getStringList('clients') ?? [];

    setState(() {
      clients =
          savedClients
              .map((item) => ClientEntry.fromJson(jsonDecode(item)))
              .toList();
      isLoading = false;
    });
  }

  Future<void> _saveClients() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encodedClients =
        clients.map((client) => jsonEncode(client.toJson())).toList();

    await prefs.setStringList('clients', encodedClients);
  }

  Future<void> _addClient() async {
    final klient = klientController.text.trim();
    final telefon = telefonController.text.trim();
    final marka = markaController.text.trim();
    final silnik = silnikController.text.trim();
    final nadwozie = nadwozieController.text.trim();
    final opis = opisController.text.trim();

    if (klient.isEmpty ||
        telefon.isEmpty ||
        marka.isEmpty ||
        silnik.isEmpty ||
        nadwozie.isEmpty ||
        opis.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uzupełnij wszystkie pola klienta')),
      );
      return;
    }

    final newClient = ClientEntry(
      klient: klient,
      telefon: telefon,
      marka: marka,
      silnik: silnik,
      nadwozie: nadwozie,
      opis: opis,
    );

    setState(() {
      clients.add(newClient);
    });

    await _saveClients();

    klientController.clear();
    telefonController.clear();
    markaController.clear();
    silnikController.clear();
    nadwozieController.clear();
    opisController.clear();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Dodano klienta do bazy')));
  }

  Future<void> _removeClient(int index) async {
    setState(() {
      clients.removeAt(index);
    });
    await _saveClients();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Baza klientów')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildTextField(
                    controller: klientController,
                    label: 'Klient',
                  ),
                  _buildTextField(
                    controller: telefonController,
                    label: 'Numer telefonu',
                  ),
                  _buildTextField(
                    controller: markaController,
                    label: 'Marka samochodu',
                  ),
                  _buildTextField(
                    controller: silnikController,
                    label: 'Silnik',
                  ),
                  _buildTextField(
                    controller: nadwozieController,
                    label: 'Nadwozie',
                  ),
                  _buildTextField(
                    controller: opisController,
                    label: 'Opis',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _addClient,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Dodaj klienta'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child:
                clients.isEmpty
                    ? const Center(child: Text('Brak klientów w bazie'))
                    : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: clients.length,
                      itemBuilder: (context, index) {
                        final client = clients[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(client.klient),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Telefon: ${client.telefon}'),
                                Text('Marka: ${client.marka}'),
                                Text('Silnik: ${client.silnik}'),
                                Text('Nadwozie: ${client.nadwozie}'),
                                Text('Opis: ${client.opis}'),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _removeClient(index),
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  List<CalendarEntry> services = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedEntries =
        prefs.getStringList('calendarEntries') ?? [];

    final loadedServices =
        savedEntries
            .map((item) => CalendarEntry.fromJson(jsonDecode(item)))
            .toList();

    loadedServices.sort((a, b) {
      final aDate = _parseDate(a.dataWykonania);
      final bDate = _parseDate(b.dataWykonania);
      return aDate.compareTo(bDate);
    });

    setState(() {
      services = loadedServices;
      isLoading = false;
    });
  }

  DateTime _parseDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) {
      return DateTime(2100);
    }
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chronologiczne usługi'),
        actions: [
          IconButton(onPressed: _loadServices, icon: const Icon(Icons.refresh)),
        ],
      ),
      body:
          services.isEmpty
              ? const Center(child: Text('Brak zapisanych usług'))
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        '${service.dataWykonania} - ${service.usluga}',
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Klient: ${service.klient}'),
                          Text('Status: ${service.status}'),
                          Text('Telefon: ${service.telefon}'),
                          Text('Marka: ${service.marka}'),
                          Text('Silnik: ${service.silnik}'),
                          Text('Nadwozie: ${service.nadwozie}'),
                          Text('Opis: ${service.opis}'),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
