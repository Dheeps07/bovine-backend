import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../models/prediction.dart';
import 'result_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';
import 'splash_screen.dart';
import '../widgets/cow_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api    = ApiService();
  final _db     = DatabaseService();
  final _picker = ImagePicker();

  bool _loading   = false;
  bool _serverOk  = false;
  int  _scanCount = 0;
  int  _lsdCount  = 0;

  static const _navy = Color(0xFF0D1B2A);
  static const _cyan = Color(0xFF00E5FF);
  static const _bg   = Color(0xFFF8FAFF);

  @override
  void initState() {
    super.initState();
    _checkServer();
    _loadStats();
  }

  Future<void> _checkServer() async {
     try {
    // First request wakes Railway up
    final ok = await _api.checkHealth();
    if (mounted) setState(() => _serverOk = ok);
    // Second check after wake up
    if (ok) {
      await Future.delayed(const Duration(seconds: 2));
      final ok2 = await _api.checkHealth();
      if (mounted) setState(() => _serverOk = ok2);
    }
  } catch (_) {
    if (mounted) setState(() => _serverOk = false);
  }
  }

  Future<void> _loadStats() async {
    final scans = await _db.getAllScans();
    final lsd   = scans.where((s) => s['lsd_detected'] == 1).length;
    if (mounted) setState(() {
      _scanCount = scans.length;
      _lsdCount  = lsd;
    });
  }

  Future<void> _pickAndAnalyse() async {
    final picked = await _picker.pickImage(
      source:       ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _loading = true);

    try {
      final result = await _api.predict(File(picked.path));
      final id     = await _db.insertScan(result);
      if (!mounted) return;
      setState(() => _loading = false);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            prediction: Prediction(
              id:          id,
              animalType:  result.animalType,
              origin:      result.origin,
              breed:       result.breed,
              breedConf:   result.breedConf,
              top3Breeds:  result.top3Breeds,
              lsdResult:   result.lsdResult,
              lsdConf:     result.lsdConf,
              lsdDetected: result.lsdDetected,
              imagePath:   result.imagePath,
              scannedAt:   result.scannedAt,
            ),
          ),
        ),
      );
      _loadStats();
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e',
              style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _userName {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? user?.email ?? 'Farmer';
    return name.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          // ── Navy header ────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned:         true,
            backgroundColor: _navy,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.history, color: Colors.white),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HistoryScreen()),
                  );
                  _loadStats();
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: _signOut,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _navy,
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A2F4A),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                              child: CowIcon(size: 24)),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'BovineAI',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$_greeting, $_userName 👋',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Ready to analyse your cattle?',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // ── Server status ───────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _serverOk
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _serverOk
                            ? Colors.green.shade200
                            : Colors.red.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            color: _serverOk
                                ? Colors.green
                                : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _serverOk
                              ? 'Server connected — ready to analyse'
                              : 'Server offline — check connection',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: _serverOk
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _checkServer,
                          child: Icon(Icons.refresh,
                              size: 16,
                              color: _serverOk
                                  ? Colors.green
                                  : Colors.red),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Stats row ───────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          value: '$_scanCount',
                          label: 'Total scans',
                          color: _navy,
                          bg:    const Color(0xFFEEF2FF),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          value: '$_lsdCount',
                          label: 'LSD alerts',
                          color: _lsdCount > 0
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                          bg: _lsdCount > 0
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Main analyse button ─────────────────────
                  GestureDetector(
                    onTap: _serverOk && !_loading
                        ? _pickAndAnalyse
                        : null,
                    child: Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: _serverOk ? _navy : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _loading
                          ? Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const CircularProgressIndicator(
                                      color: Colors.white),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Analysing...',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1A2F4A),
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.photo_library_outlined,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Select from Gallery',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tap to analyse cattle breed + LSD',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Info cards ──────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          icon:  Icons.pets,
                          title: 'Breed ID',
                          sub:   '12 cattle breeds',
                          color: const Color(0xFF185FA5),
                          bg:    const Color(0xFFE6F1FB),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon:  Icons.health_and_safety_outlined,
                          title: 'LSD Detect',
                          sub:   'AI skin analysis',
                          color: Colors.green.shade700,
                          bg:    Colors.green.shade50,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat card ─────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String value, label;
  final Color  color, bg;
  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: color,
              )),
          Text(label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: Colors.grey,
              )),
        ],
      ),
    );
  }
}

// ── Info card ─────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String   title, sub;
  final Color    color, bg;
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color:        bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A2A3A),
                  )),
              Text(sub,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.grey,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}