
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/onboarding_model.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.data,
  });

  final OnboardingModel data;

  // Couleurs exactes des HTML
  static const Color _titleColor = Color(0xFF212121);   // text-[#212121]
  static const Color _descColor  = Color(0xFF616161);   // text-[#616161]

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 60,
          child: _IllustrationSection(data: data),
        ),

        Expanded(
          flex: 40,
          child: _ContentSection(
            title:       data.title,
            description: data.description,
            titleColor:  _titleColor,
            descColor:   _descColor,
          ),
        ),
      ],
    );
  }
}

class _IllustrationSection extends StatelessWidget {
  const _IllustrationSection({required this.data});
  final OnboardingModel data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: data.bgColor,
      child: Stack(
        children: [
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: data.blobColor.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: null,
            bottom: 20,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFFFDDB5).withOpacity(0.15), // tertiary-fixed
                shape: BoxShape.circle,
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Image.asset(
                data.illustration,
                fit: BoxFit.contain,
                // Fallback si asset absent
                errorBuilder: (_, __, ___) => _IllustrationFallback(
                  blobColor: data.blobColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Fallback SVG-like placeholder si image manquante
class _IllustrationFallback extends StatelessWidget {
  const _IllustrationFallback({required this.blobColor});
  final Color blobColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        color: blobColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Icon(
        Icons.eco_outlined,
        size: 80,
        color: const Color(0xFF1B5E20).withOpacity(0.5),
      ),
    );
  }
}

// ── Zone texte ────────────────────────────────────────────────
class _ContentSection extends StatelessWidget {
  const _ContentSection({
    required this.title,
    required this.description,
    required this.titleColor,
    required this.descColor,
  });

  final String title;
  final String description;
  final Color  titleColor;
  final Color  descColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white, // bg-white dans les HTML
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // h1 — font-montserrat font-bold text-[20px]
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w700,
              fontSize: 20,
              height: 1.3,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 12),
          // p — font-opensans text-[14px] leading-relaxed
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: GoogleFonts.openSans(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                height: 1.6,
                color: descColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
