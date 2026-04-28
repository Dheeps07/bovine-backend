import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _db = DatabaseService();
  List<Map<String, dynamic>> _scans   = [];
  List<Map<String, dynamic>> _filtered = [];
  bool   _loading  = true;
  String _filter   = 'All';

  static const _navy = Color(0xFF0D1B2A);
  static const _bg   = Color(0xFFF8FAFF);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final scans = await _db.getAllScans();
    setState(() {
      _scans    = scans;
      _filtered = scans;
      _loading  = false;
    });
  }

  void _applyFilter(String f) {
    setState(() {
      _filter = f;
      if (f == 'All') {
        _filtered = _scans;
      } else if (f == 'LSD') {
        _filtered = _scans
            .where((s) => s['lsd_detected'] == 1)
            .toList();
      } else if (f == 'Normal') {
        _filtered = _scans
            .where((s) => s['lsd_detected'] == 0)
            .toList();
      }
    });
  }

  Future<void> _delete(int id) async {
    await _db.deleteScan(id);
    _load();
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Clear history',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Delete all scan records?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Delete all',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.clearAll();
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────
          SliverAppBar(
            pinned:          true,
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            title: Text(
              'Scan History',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color:      Colors.white,
                fontSize:   16,
              ),
            ),
            actions: [
              if (_scans.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep,
                      color: Colors.white),
                  onPressed: _clearAll,
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Container(
                color:   _navy,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: ['All', 'LSD', 'Normal'].map((f) {
                    final selected = _filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => _applyFilter(f),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white
                                : Colors.white12,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            f,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected ? _navy : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // ── Content ─────────────────────────────────────
          if (_loading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_filtered.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history,
                        size: 72, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text(
                      _filter == 'All'
                          ? 'No scans yet'
                          : 'No $_filter scans found',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Analyse your first cattle image',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final s           = _filtered[i];
                    final lsdDetected = s['lsd_detected'] == 1;
                    final date        = DateFormat('dd MMM yyyy, hh:mm a')
                        .format(DateTime.parse(s['scanned_at']));

                    return Dismissible(
                      key: Key(s['id'].toString()),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color:        Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete,
                            color: Colors.white),
                      ),
                      onDismissed: (_) => _delete(s['id'] as int),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color:        Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFE8EDF5)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: File(s['image_path']).existsSync()
                                ? Image.file(
                                    File(s['image_path']),
                                    width:  56,
                                    height: 56,
                                    fit:    BoxFit.cover,
                                  )
                                : Container(
                                    width:  56,
                                    height: 56,
                                    color:  Colors.grey.shade100,
                                    child:  const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.grey,
                                    ),
                                  ),
                          ),
                          title: Text(
                            s['breed'],
                            style: GoogleFonts.poppins(
                              fontSize:   14,
                              fontWeight: FontWeight.w700,
                              color:      _navy,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical:   2),
                                    decoration: BoxDecoration(
                                      color: lsdDetected
                                          ? Colors.red.shade50
                                          : Colors.green.shade50,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      lsdDetected
                                          ? 'LSD Detected'
                                          : 'Normal',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: lsdDetected
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    s['animal_type'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color:    Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                date,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color:    Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          trailing: Icon(
                            lsdDetected
                                ? Icons.warning_rounded
                                : Icons.check_circle,
                            color: lsdDetected
                                ? Colors.red
                                : Colors.green,
                            size: 24,
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}