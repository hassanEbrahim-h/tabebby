import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../home/home_screen.dart';
import '../doctor/doctor_dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  bool _loading = false;
  String? _error;

  final supabase = Supabase.instance.client;

  Future<void> _login() async {

    setState(() {
      _loading = true;
      _error = null;
    });

    try {

      // تسجيل الدخول
      final response =
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      final user = response.user;

      if (user == null) {
        throw Exception("لم يتم تسجيل الدخول");
      }

      // البحث هل المستخدم دكتور
      final doctor = await supabase
          .from('doctors')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (!mounted) return;

      // لو دكتور
      if (doctor != null) {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorDashboardScreen(
              doctorId: doctor['id'].toString(),
            ),
          ),
        );

      } else {

        // لو مريض
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      }

    } catch (e) {

      if (mounted) {

        setState(() {
          _error = 'الإيميل أو كلمة السر غلط';
        });

      }

    } finally {

      if (mounted) {

        setState(() {
          _loading = false;
        });

      }
    }
  }

  @override
  void dispose() {

    _emailController.dispose();
    _passController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,

            colors: [
              Color(0xFF1a4f7a),
              Color(0xFF0d3155),
            ],

          ),

        ),

        child: SafeArea(

          child: Padding(

            padding: const EdgeInsets.all(24),

            child: Column(

              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                const Icon(
                  Icons.local_hospital,
                  size: 80,
                  color: Colors.white,
                ),

                const SizedBox(height: 16),

                const Text(
                  'طبيبي',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const Text(
                  'دليل أطباء دسوق',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 48),

                TextField(

                  controller: _emailController,

                  keyboardType:
                  TextInputType.emailAddress,

                  textDirection:
                  TextDirection.rtl,

                  decoration: InputDecoration(

                    hintText:
                    'البريد الإلكتروني',

                    filled: true,

                    fillColor:
                    Colors.white,

                    border:
                    OutlineInputBorder(

                      borderRadius:
                      BorderRadius.circular(12),

                      borderSide:
                      BorderSide.none,

                    ),

                    prefixIcon:
                    const Icon(Icons.email),

                  ),

                ),

                const SizedBox(height: 16),

                TextField(

                  controller:
                  _passController,

                  obscureText: true,

                  textDirection:
                  TextDirection.rtl,

                  decoration:
                  InputDecoration(

                    hintText:
                    'كلمة السر',

                    filled: true,

                    fillColor:
                    Colors.white,

                    border:
                    OutlineInputBorder(

                      borderRadius:
                      BorderRadius.circular(12),

                      borderSide:
                      BorderSide.none,

                    ),

                    prefixIcon:
                    const Icon(Icons.lock),

                  ),

                ),

                if (_error != null) ...[

                  const SizedBox(height: 8),

                  Text(
                    _error!,
                    style:
                    const TextStyle(
                      color: Colors.red,
                    ),
                  ),

                ],

                const SizedBox(height: 24),

                SizedBox(

                  width: double.infinity,
                  height: 52,

                  child:
                  ElevatedButton(

                    onPressed:
                    _loading ? null : _login,

                    style:
                    ElevatedButton.styleFrom(

                      backgroundColor:
                      Colors.white,

                      foregroundColor:
                      const Color(0xFF1a4f7a),

                      shape:
                      RoundedRectangleBorder(

                        borderRadius:
                        BorderRadius.circular(12),

                      ),

                    ),

                    child: _loading

                        ? const CircularProgressIndicator()

                        : const Text(

                      'دخول',

                      style: TextStyle(

                        fontSize: 18,

                        fontWeight:
                        FontWeight.bold,

                      ),

                    ),

                  ),

                ),

                const SizedBox(height: 16),

                TextButton(

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                        const RegisterScreen(),

                      ),

                    );

                  },

                  child: const Text(

                    'مش عندك حساب؟ سجّل دلوقتي',

                    style: TextStyle(
                      color: Colors.white70,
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