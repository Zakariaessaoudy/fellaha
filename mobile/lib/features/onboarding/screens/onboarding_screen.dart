
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../client/screens/product_detail_screen.dart';
import '../../farmer/screens/Product.dart';
import '../models/onboarding_model.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/onboarding_dots.dart';
import '../../../core/storage/local_storage.dart';
import '../../client/screens/profil_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  late final Produit product;
  // Couleurs extraites des HTML
  static const Color _btnColor     = Color(0xFF1B5E20);
  static const Color _btnTextColor = Color(0xFFFFFFFF);
  static const Color _bgWhite      = Color(0xFFFFFFFF);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ── Navigation ─────────────────────────────────────────────
  Future<void> _next() async {
    if (_currentPage < OnboardingModel.pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      await _finish();
    }
  }

  Future<void> _finish() async {
    await LocalStorage.setOnboardingSeen();

    if (!mounted) return;

    context.go('/explore');
  }

  // ── Build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // Status bar transparent (pas de teinte)
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    final isLast = _currentPage == OnboardingModel.pages.length - 1;

    return Scaffold(
      backgroundColor: _bgWhite,
      body: SafeArea(
        child: Column(
          children: [
            // ── PageView ─────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: OnboardingModel.pages.length,
                itemBuilder: (_, i) => OnboardingPage(
                  data: OnboardingModel.pages[i],
                ),
              ),
            ),

            // ── Footer (dots + bouton) ────────────────────
            _Footer(
              currentPage: _currentPage,
              isLast: isLast,
              btnColor: _btnColor,
              btnTextColor: _btnTextColor,
              onNext: _next,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Footer ───────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  const _Footer({
    required this.currentPage,
    required this.isLast,
    required this.btnColor,
    required this.btnTextColor,
    required this.onNext,
  });

  final int     currentPage;
  final bool    isLast;
  final Color   btnColor;
  final Color   btnTextColor;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Dots
          OnboardingDots(
            count:   OnboardingModel.pages.length,
            current: currentPage,
          ),
          const SizedBox(height: 32),

          // Bouton Suivant / Commencer
          // h-[56px] bg-[#1B5E20] rounded-xl font-bold text-base
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: btnColor,
                foregroundColor: btnTextColor,
                elevation: 4,
                shadowColor: btnColor.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12), // rounded-xl
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isLast ? 'Commencer' : 'Suivant',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: btnTextColor,
                    ),
                  ),
                  if (!isLast) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward,
                      size: 20,
                      color: Colors.white,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
