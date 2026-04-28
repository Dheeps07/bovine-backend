import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/cow_icon.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double>   _fadeAnim;
  late Animation<double>   _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnim  = CurvedAnimation(
        parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            user != null ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width:  110,
                  height: 110,
                  decoration: BoxDecoration(
                    color:        const Color(0xFF1A2F4A),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Center(
                    child: CowIcon(size: 64),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'BovineAI',
                  style: GoogleFonts.poppins(
                    fontSize:    36,
                    fontWeight:  FontWeight.w800,
                    color:       Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'DETECT · PROTECT',
                  style: GoogleFonts.poppins(
                    fontSize:    11,
                    fontWeight:  FontWeight.w600,
                    color:       const Color(0xFF00E5FF),
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 60),
                const SizedBox(
                  width:  24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color:       Color(0xFF00E5FF),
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