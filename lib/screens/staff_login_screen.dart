import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app_strings.dart';
import 'staff_dashboard_screen.dart';

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  String _role = 'Receptionist';
  bool _hidePassword = true;
  bool _loading = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _signIn(AppStrings s) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showMessage(s.enterEmailPassword);
      return;
    }
    setState(() => _loading = true);
    try {
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      final uid = credential.user!.uid;
      final doc = await FirebaseFirestore.instance
          .collection('staff')
          .doc(uid)
          .get();
      if (!doc.exists) {
        await FirebaseAuth.instance.signOut();
        _showMessage(s.staffProfileNotFound);
        return;
      }
      final data = doc.data() ?? <String, dynamic>{};
      final actualRole = (data['role'] ?? '').toString();
      if (actualRole != _role) {
        await FirebaseAuth.instance.signOut();
        _showMessage(s.wrongPortal);
        return;
      }
      final name = (data['name'] ?? '').toString();
      // Phase 7: Doctor ke liye uid aur pehle se saved doctorId bhi bhejte
      // hain, taaki usay sirf apni queue nazar aaye.
      final doctorId = (data['doctorId'] ?? '').toString();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => StaffDashboardScreen(
            name: name,
            role: actualRole,
            uid: uid,
            doctorId: doctorId,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'invalid-email') {
        _showMessage(s.invalidCredentials);
      } else {
        _showMessage(s.loginFailed);
      }
    } catch (_) {
      _showMessage(s.loginFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword(AppStrings s) async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMessage(s.enterEmailFirst);
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showMessage(s.resetEmailSent);
    } catch (_) {
      _showMessage(s.loginFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: clinicQUrdu,
      builder: (context, urdu, _) {
        final s = AppStrings(urdu);
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(s.staffLogin),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              children: [
                Text(
                  s.welcomeBack,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  s.staffLoginHint,
                  style:
                      const TextStyle(color: Color(0xFF64748B), height: 1.4),
                ),
                const SizedBox(height: 26),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: InputDecoration(
                    labelText: s.role,
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                        value: 'Receptionist', child: Text(s.receptionist)),
                    DropdownMenuItem(value: 'Doctor', child: Text(s.doctor)),
                    DropdownMenuItem(value: 'Admin', child: Text(s.admin)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _role = value);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: s.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  decoration: InputDecoration(
                    labelText: s.password,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => _forgotPassword(s),
                    child: Text(s.forgotPassword),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0E7C86),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _loading ? null : () => _signIn(s),
                    child: _loading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : Text(
                            s.signIn,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  s.patientNoAccount,
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: Color(0xFF64748B), height: 1.45),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
