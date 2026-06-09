import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'firebase_options.dart';
import '../services/firebase_auth_service.dart';

import 'alignment_stub.dart' if (dart.library.html) 'dart:html'
    as universal_html;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apex Trust Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F172A),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

// =========================================================================
// AUTH GATE
// =========================================================================
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
                child: CircularProgressIndicator(color: Color(0xFF10B981))),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          return const MainNavigationShell();
        }
        return const LoginScreen();
      },
    );
  }
}

// =========================================================================
// PREMIUM LOGIN SCREEN
// =========================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _authService.signInWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().split(']').last),
            backgroundColor: Colors.redAccent,
          ),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF020617), Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withOpacity(0.4),
                borderRadius: BorderRadius.circular(24),
                border:
                    Border.all(color: const Color(0xFF334155).withOpacity(0.5)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.shield,
                        size: 64, color: Color(0xFF10B981)),
                    const SizedBox(height: 16),
                    const Text(
                      "Apex Trust",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Secure Digital Banking Gateway",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Email Address",
                        labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.email_outlined,
                            color: Color(0xFF94A3B8)),
                        filled: true,
                        fillColor: const Color(0xFF0F172A).withOpacity(0.8),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF334155))),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF10B981))),
                      ),
                      validator: (val) =>
                          val!.isEmpty ? "Please enter your email" : null,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Password",
                        labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.lock_outline,
                            color: Color(0xFF94A3B8)),
                        suffixIcon: IconButton(
                          icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF94A3B8)),
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0F172A).withOpacity(0.8),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF334155))),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF10B981))),
                      ),
                      validator: (val) =>
                          val!.isEmpty ? "Please enter your password" : null,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen())),
                        child: const Text("Forgot Password?",
                            style: TextStyle(
                                color: Color(0xFF10B981),
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: const Color(0xFF020617),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Color(0xFF020617), strokeWidth: 2))
                          : const Text("Login",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SignupScreen())),
                      child: const Text("Sign In",
                          style: TextStyle(color: Color(0xFFCBD5E1))),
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
}

// =========================================================================
// MAIN NAVIGATION SHELL HUB
// =========================================================================
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _appPages = [
    const HomeScreen(),
    const WalletScreen(),
    const MessageScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _appPages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF334155), width: 0.5)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF0F172A),
          selectedItemColor: const Color(0xFF10B981),
          unselectedItemColor: const Color(0xFF64748B),
          currentIndex: _currentIndex,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle:
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_rounded), label: "Home"),
            BottomNavigationBarItem(
                icon: Icon(Icons.credit_card_rounded), label: "Cards"),
            BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                label: "Support"),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// HOMEPAGE COMPONENT (Includes View Statistics Module)
// =========================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _currentBalance = 12904.90;
  double _loanBalance = 0.00;
  String? _profileBlobUrl;
  bool _hideFinancialDetails = false;

  final List<Map<String, dynamic>> _transactions = [
    {
      "title": "Global Hosting Server",
      "date": "Just now",
      "amount": 45.00,
      "icon": Icons.dns_outlined,
      "color": Colors.cyan
    },
    {
      "title": "Dribbble Subs",
      "date": "Yesterday",
      "amount": 15.00,
      "icon": Icons.palette_outlined,
      "color": const Color(0xFFEA4C89)
    },
    {
      "title": "Spotify Premium",
      "date": "09.30",
      "amount": 12.90,
      "icon": Icons.audiotrack_outlined,
      "color": const Color(0xFF1DB954)
    },
  ];

  void _addLocalTransaction(double amount, String title, String dateDetail,
      IconData iconData, Color activeColor) {
    setState(() {
      _transactions.insert(0, {
        "title": title,
        "date": dateDetail,
        "amount": amount,
        "icon": iconData,
        "color": activeColor
      });
    });
  }

  void _pickProfileImageFromDevice() {
    if (kIsWeb) {
      final universal_html.FileUploadInputElement uploadInput =
          universal_html.FileUploadInputElement();
      uploadInput.accept = 'image/*';
      uploadInput.click();

      uploadInput.onChange.listen((e) {
        final files = uploadInput.files;
        if (files != null && files.isNotEmpty) {
          final file = files[0];
          setState(() {
            _profileBlobUrl = universal_html.Url.createObjectUrlFromBlob(file);
          });
        }
      });
    }
  }

  void _openTransferModal(BuildContext context) {
    final accountNumberController = TextEditingController();
    final amountController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Transfer via Account Number",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 16),
            TextField(
              controller: accountNumberController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: "Recipient Account Number",
                  labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF334155)))),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: "Amount (\$)",
                  labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF334155)))),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: const Color(0xFF020617),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () {
                final amt = double.tryParse(amountController.text) ?? 0.0;
                final accNum = accountNumberController.text.trim();
                if (amt > 0 && amt <= _currentBalance && accNum.isNotEmpty) {
                  setState(() => _currentBalance -= amt);
                  _addLocalTransaction(amt, "Transfer to Acc: $accNum",
                      "Sent Today", Icons.arrow_outward, Colors.redAccent);
                  Navigator.pop(context);
                }
              },
              child: const Text("Confirm Secure Transfer",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _openBillsModal(BuildContext context) {
    final amountController = TextEditingController();
    String selectedBiller = "Camwater";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 24,
              left: 24,
              right: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Pay Utility Bills",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedBiller,
                dropdownColor: const Color(0xFF0F172A),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(
                      value: "Camwater",
                      child: Text("Camwater (Water Supply)")),
                  DropdownMenuItem(
                      value: "Socadel",
                      child: Text("Socadel (Electricity Services)")),
                ],
                onChanged: (val) => setModalState(() => selectedBiller = val!),
                decoration: const InputDecoration(
                    labelText: "Select Utility Provider",
                    labelStyle: TextStyle(color: Color(0xFF94A3B8))),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                    labelText: "Bill Amount (\$)",
                    labelStyle: TextStyle(color: Color(0xFF94A3B8))),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: const Color(0xFF020617),
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () {
                  final amt = double.tryParse(amountController.text) ?? 0.0;
                  if (amt > 0 && amt <= _currentBalance) {
                    setState(() => _currentBalance -= amt);
                    _addLocalTransaction(amt, selectedBiller, "Paid Today",
                        Icons.receipt_long, Colors.orangeAccent);
                    Navigator.pop(context);
                  }
                },
                child: const Text("Authorize Payment",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  void _openLoanModal(BuildContext context) {
    final amountController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Instant Micro-Loan Hub",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 8),
            Text("Active obligations: \$${_loanBalance.toStringAsFixed(2)}",
                style: const TextStyle(color: Colors.orangeAccent)),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: "Loan Capital (\$)",
                  labelStyle: TextStyle(color: Color(0xFF94A3B8))),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: const Color(0xFF020617),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () {
                final amt = double.tryParse(amountController.text) ?? 0.0;
                if (amt > 0) {
                  setState(() {
                    _currentBalance += amt;
                    _loanBalance += amt;
                  });
                  _addLocalTransaction(
                      amt,
                      "Micro Loan Credit",
                      "Credited Today",
                      Icons.add_moderator_rounded,
                      Colors.greenAccent);
                  Navigator.pop(context);
                }
              },
              child: const Text("Request Credit Disbursal",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Statistics Visual Dialog Module
  void _viewStatisticsBreakdown(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Monthly Expense Statistics",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 24),
            _buildStatProgressBar(
                "Hosting & Infrastructure", 0.65, Colors.cyan, "65%"),
            const SizedBox(height: 16),
            _buildStatProgressBar(
                "Design & UI Frameworks", 0.20, const Color(0xFFEA4C89), "20%"),
            const SizedBox(height: 16),
            _buildStatProgressBar("Entertainment & Stream Subs", 0.15,
                const Color(0xFF1DB954), "15%"),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context),
              child: const Text("Dismiss Analytical View"),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatProgressBar(
      String label, double val, Color progressColor, String percentStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            Text(percentStr,
                style: TextStyle(
                    color: progressColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
            value: val,
            color: progressColor,
            backgroundColor: const Color(0xFF1E293B),
            minHeight: 6),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF020617), Color(0xFF0F172A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: _pickProfileImageFromDevice,
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: const Color(0xFF1E293B),
                              child: _profileBlobUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        _profileBlobUrl!,
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Icon(Icons.add_a_photo_outlined,
                                      color: Color(0xFF10B981), size: 18),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Welcome back,",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: const Color(0xFF94A3B8))),
                              const Text("Mbanam Eugene",
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.bar_chart_rounded,
                            color: Color(0xFF10B981), size: 28),
                        onPressed: () => _viewStatisticsBreakdown(
                            context), // View Statistics Trigger
                      )
                    ],
                  ),
                  const SizedBox(height: 36),
                  Text(
                    _hideFinancialDetails
                        ? "\$ ••••••"
                        : "\$${_currentBalance.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -1),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _hideFinancialDetails
                            ? "Card: •••• •••• •••• ••••"
                            : "Card: **** **** 1234",
                        style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                            letterSpacing: 0.5),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          _hideFinancialDetails
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: const Color(0xFF10B981),
                        ),
                        onPressed: () => setState(() =>
                            _hideFinancialDetails = !_hideFinancialDetails),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 2.2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _buildGridActionButton(Icons.auto_graph_rounded,
                          "Instant Loans", () => _openLoanModal(context)),
                      _buildGridActionButton(Icons.sync_alt_rounded,
                          "Wire Transfer", () => _openTransferModal(context)),
                      _buildGridActionButton(Icons.send_rounded, "Send Funds",
                          () => _openTransferModal(context)),
                      _buildGridActionButton(Icons.receipt_rounded, "Pay Bills",
                          () => _openBillsModal(context)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _openBillsModal(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: const Color(0xFF334155))),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.payment_outlined,
                                    size: 18, color: Color(0xFF94A3B8)),
                                SizedBox(width: 8),
                                Text("Camwater / Socadel",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                        color: Colors.white))
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const BankingQuizScreen())),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [
                                Color(0xFF065F46),
                                Color(0xFF047857)
                              ]),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.emoji_events_outlined,
                                    size: 18, color: Colors.white),
                                SizedBox(width: 8),
                                Text("Financial Quiz",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Colors.white))
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Activity History",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      TextButton(
                        onPressed: () => _viewStatisticsBreakdown(context),
                        child: const Text("View Statistics",
                            style: TextStyle(
                                color: Color(0xFF10B981), fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _transactions.length,
                    itemBuilder: (context, index) {
                      final tx = _transactions[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B).withOpacity(0.3),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: const Color(0xFF0F172A),
                                child: Icon(tx['icon'],
                                    color: tx['color'], size: 18),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tx['title'],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.white)),
                                    const SizedBox(height: 2),
                                    Text(tx['date'],
                                        style: const TextStyle(
                                            color: Color(0xFF94A3B8),
                                            fontSize: 11)),
                                  ],
                                ),
                              ),
                              Text(
                                "-\$${tx['amount'].toStringAsFixed(2)}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.white),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridActionButton(
      IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withOpacity(0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF10B981)),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// ACTIVE CARD MANAGEMENT WALLET (Add Card Functionality)
// =========================================================================
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final List<String> _userCards = ["**** **** **** 1234"];

  void _openAddCardSheet(BuildContext context) {
    final cardController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Link External Debit Card",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 16),
            TextField(
              controller: cardController,
              maxLength: 16,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "16-Digit Card Number",
                labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF334155))),
                counterStyle: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: const Color(0xFF020617)),
              onPressed: () {
                final input = cardController.text.trim();
                if (input.length == 16) {
                  setState(() {
                    _userCards.add("**** **** **** ${input.substring(12)}");
                  });
                  Navigator.pop(context);
                }
              },
              child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.0),
                  child: Text("Securely Add Card",
                      style: TextStyle(fontWeight: FontWeight.bold))),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF020617),
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Your Vault Cards",
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _userCards.length,
                itemBuilder: (context, index) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)]),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.shield_rounded,
                              color: Color(0xFF10B981), size: 28),
                          Text("PLATINUM SECURE",
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10B981))),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text(_userCards[index],
                          style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("MBNAM EUGENE",
                              style: TextStyle(
                                  color: Color(0xFF94A3B8), fontSize: 12)),
                          Text("12 / 29",
                              style: TextStyle(
                                  color: Color(0xFF94A3B8), fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: const Color(0xFF020617),
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () => _openAddCardSheet(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text("Add New Card",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// REALTIME CUSTOMER COMMUNICATION FEEDBACK ENGINE
// =========================================================================
class MessageScreen extends StatefulWidget {
  const MessageScreen({super.key});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  final List<Map<String, dynamic>> _messages = [
    {
      "text": "Hello Eugene, how can Apex Help Desk support you today?",
      "isBank": true
    },
  ];
  final _msgController = TextEditingController();

  void _sendUserMessage() {
    final text = _msgController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _messages.add({"text": text, "isBank": false});
        _msgController.clear();
      });

      // Auto response mock timing logic
      Timer(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _messages.add({
              "text":
                  "Thank you for reaching out. A compliance officer has been notified regarding your session inquiry.",
              "isBank": true
            });
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text("Support Communication",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white)),
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg['isBank']
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: const BoxConstraints(maxWidth: 290),
                    decoration: BoxDecoration(
                      color: msg['isBank']
                          ? const Color(0xFF1E293B)
                          : const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      msg['text'],
                      style: TextStyle(
                          color: msg['isBank']
                              ? Colors.white
                              : const Color(0xFF020617),
                          fontSize: 14),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
                border: Border(
                    top: BorderSide(color: Color(0xFF334155), width: 0.5))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                        hintText: "Type secure message...",
                        hintStyle: TextStyle(color: Color(0xFF64748B)),
                        border: InputBorder.none),
                  ),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.send_rounded, color: Color(0xFF10B981)),
                  onPressed: _sendUserMessage,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

// =========================================================================
// PROFILE CONTROLS SCREEN
// =========================================================================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF020617),
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 44,
                backgroundColor: Color(0xFF1E293B),
                child: Icon(Icons.person, size: 48, color: Color(0xFF10B981)),
              ),
              const SizedBox(height: 16),
              const Text(
                "Mbanam Eugene",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  children: [
                    _buildProfileRow(Icons.work_outline_rounded, "Work Type",
                        "Application Developer"),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Divider(color: Color(0xFF334155), height: 1),
                    ),
                    _buildProfileRow(
                        Icons.dialpad_rounded, "Number", "+237 6xx-xxx-xxx"),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withOpacity(0.15),
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(
                          color: Colors.redAccent, width: 0.5)),
                ),
                onPressed: () => FirebaseAuth.instance.signOut(),
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text("Logout",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF10B981), size: 22),
        const SizedBox(width: 14),
        Text(label,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
      ],
    );
  }
}

// =========================================================================
// FINANCIAL QUIZ ENGINE SCREEN
// =========================================================================
class BankingQuizScreen extends StatefulWidget {
  const BankingQuizScreen({super.key});

  @override
  State<BankingQuizScreen> createState() => _BankingQuizScreenState();
}

class _BankingQuizScreenState extends State<BankingQuizScreen> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _quizCompleted = false;

  final List<Map<String, dynamic>> _quizQuestions = [
    {
      "question": "What is the primary function of a Central Bank?",
      "options": [
        "Provide personal loans",
        "Manage a country's currency and monetary policy",
        "Sell insurance policies",
        "Run stock markets"
      ],
      "answerIndex": 1
    },
    {
      "question": "Which of the following describes an interest rate?",
      "options": [
        "A fee for opening a bank account",
        "The cost of borrowing money expressed as a percentage",
        "The total money in your balance",
        "Government tax on transactions"
      ],
      "answerIndex": 1
    },
    {
      "question":
          "What does a high Credit Score indicate to financial institutions?",
      "options": [
        "Low financial reliability",
        "High risk of default",
        "Excellent financial reliability and low credit risk",
        "Excessive debt loads"
      ],
      "answerIndex": 2
    }
  ];

  void _answerQuestion(int selectedIndex) {
    if (selectedIndex == _quizQuestions[_currentQuestionIndex]['answerIndex']) {
      _score += 10;
    }
    setState(() {
      if (_currentQuestionIndex + 1 < _quizQuestions.length) {
        _currentQuestionIndex++;
      } else {
        _quizCompleted = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text("Financial Literacy Quiz",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white)),
        backgroundColor: const Color(0xFF020617),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            child: _quizCompleted
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events,
                          size: 80, color: Colors.amber),
                      const SizedBox(height: 16),
                      const Text("Quiz Finished!",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 8),
                      Text("Final Score: $_score Points",
                          style: const TextStyle(
                              fontSize: 18, color: Color(0xFF94A3B8))),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: const Color(0xFF020617)),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Return to Dashboard",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      )
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LinearProgressIndicator(
                          value: (_currentQuestionIndex + 1) /
                              _quizQuestions.length,
                          backgroundColor: const Color(0xFF1E293B),
                          color: const Color(0xFF10B981)),
                      const SizedBox(height: 24),
                      Text(
                          "Question ${_currentQuestionIndex + 1} of ${_quizQuestions.length}",
                          style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      Text(_quizQuestions[_currentQuestionIndex]['question'],
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 32),
                      ...List.generate(
                        _quizQuestions[_currentQuestionIndex]['options'].length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.all(18),
                              backgroundColor: const Color(0xFF1E293B),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: const BorderSide(
                                      color: Color(0xFF334155))),
                            ),
                            onPressed: () => _answerQuestion(index),
                            child: Text(_quizQuestions[_currentQuestionIndex]
                                ['options'][index]),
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
}

// =========================================================================
// SIGNUP SCREEN
// =========================================================================
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
          title: const Text("Create Gateway Account"),
          backgroundColor: const Color(0xFF020617),
          foregroundColor: Colors.white),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                      labelText: "Email Address",
                      labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                      enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF334155)))),
                  validator: (val) => val!.isEmpty ? "Field required" : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                      labelText: "Password",
                      labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                      enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF334155)))),
                  validator: (val) =>
                      val!.length < 6 ? "Minimum 6 characters required" : null,
                ),
                const SizedBox(height: 36),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      try {
                        await FirebaseAuth.instance
                            .createUserWithEmailAndPassword(
                          email: _emailController.text.trim(),
                          password: _passwordController.text.trim(),
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())));
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: const Color(0xFF020617)),
                  child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Text("Register Account",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// FORGOT PASSWORD SCREEN
// =========================================================================
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
          title: const Text("Reset Token Link"),
          backgroundColor: const Color(0xFF020617),
          foregroundColor: Colors.white),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                  "Enter your registered email below to receive a secure recovery link.",
                  style: TextStyle(color: Color(0xFF94A3B8))),
              const SizedBox(height: 24),
              TextField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                    labelText: "Email Address",
                    labelStyle: TextStyle(color: Color(0xFF94A3B8)),
                    enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF334155)))),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: () async {
                  if (_emailController.text.isNotEmpty) {
                    try {
                      await FirebaseAuth.instance.sendPasswordResetEmail(
                          email: _emailController.text.trim());
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text("Reset Link Sent Successfully!")));
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: const Color(0xFF020617)),
                child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Text("Send Recovery Link",
                        style: TextStyle(fontWeight: FontWeight.bold))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
