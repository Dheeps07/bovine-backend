import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/prediction.dart';

class ResultScreen extends StatelessWidget {
  final Prediction prediction;
  const ResultScreen({super.key, required this.prediction});

  static const _navy = Color(0xFF0D1B2A);
  static const _bg   = Color(0xFFF8FAFF);

  @override
  Widget build(BuildContext context) {
    final p        = prediction;
    final lsdColor = p.lsdDetected ? Colors.red : Colors.green;
    final lsdBg    = p.lsdDetected
        ? Colors.red.shade50
        : Colors.green.shade50;
    final lsdBorder = p.lsdDetected
        ? Colors.red.shade200
        : Colors.green.shade200;

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          // ── Header ────────────────────────────────────────
          SliverAppBar(
            pinned:          true,
            backgroundColor: _navy,
            foregroundColor: Colors.white,
            title: Text(
              'Analysis Result',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color:      Colors.white,
                fontSize:   16,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                // ── Image ──────────────────────────────────
                Stack(
                  children: [
                    SizedBox(
                      height: 240,
                      width:  double.infinity,
                      child: File(p.imagePath).existsSync()
                          ? Image.file(
                              File(p.imagePath),
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image,
                                  size: 60, color: Colors.grey),
                            ),
                    ),
                    // Overlay badge
                    Positioned(
                      bottom: 12, left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _navy.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${p.animalType}  ·  ${p.origin}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      // ── Breed card ──────────────────────
                      _SectionCard(
                        title: 'Breed identification',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ResultRow(
                              label: 'Breed',
                              value: p.breed,
                              valueColor: _navy,
                              bold: true,
                            ),
                            const SizedBox(height: 6),
                            _ResultRow(
                              label: 'Animal type',
                              value: '${p.animalType} (${p.origin})',
                            ),
                            const SizedBox(height: 6),
                            _ResultRow(
                              label: 'Confidence',
                              value: '${p.breedConf.toStringAsFixed(1)}%',
                              valueColor: const Color(0xFF185FA5),
                              bold: true,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Top 3 predictions',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _navy,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...p.top3Breeds.map((b) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _ConfidenceBar(
                                label: b.breed,
                                value: b.confidence / 100,
                                isTop: b.breed == p.breed,
                              ),
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── LSD card ────────────────────────
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:        lsdBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: lsdBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lumpy skin disease',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _navy,
                              ),
                            ),
                            const Divider(height: 20),
                            Row(
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(
                                    color: lsdColor.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    p.lsdDetected
                                        ? Icons.warning_rounded
                                        : Icons.check_circle,
                                    color: lsdColor,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.lsdResult,
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: lsdColor,
                                        ),
                                      ),
                                      Text(
                                        'Confidence: ${p.lsdConf.toStringAsFixed(1)}%',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (p.lsdDetected) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline,
                                        color: Colors.red, size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Please consult a veterinarian and isolate this animal immediately.',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: Colors.red.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Scan time ────────────────────────
                      Center(
                        child: Text(
                          'Scanned ${DateFormat('dd MMM yyyy, hh:mm a').format(p.scannedAt)}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section card ──────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0D1B2A),
            ),
          ),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }
}

// ── Result row ────────────────────────────────────────────────
class _ResultRow extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  final bool   bold;
  const _ResultRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? const Color(0xFF1A2A3A),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Confidence bar ────────────────────────────────────────────
class _ConfidenceBar extends StatelessWidget {
  final String label;
  final double value;
  final bool   isTop;
  const _ConfidenceBar({
    required this.label,
    required this.value,
    required this.isTop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isTop
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: isTop
                    ? const Color(0xFF0D1B2A)
                    : Colors.grey,
              ),
            ),
            Text(
              '${(value * 100).toStringAsFixed(1)}%',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isTop
                    ? const Color(0xFF185FA5)
                    : Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value:           value,
            minHeight:       7,
            backgroundColor: Colors.grey.shade100,
            color: isTop
                ? const Color(0xFF0D1B2A)
                : Colors.grey.shade300,
          ),
        ),
      ],
    );
  }
}