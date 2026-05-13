// lib/features/client/screens/commandes_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../farmer/screens/Product.dart';
import '../models/commande_model.dart';
import '../models/mock_data.dart';


class CommandesScreen extends StatefulWidget {
  const CommandesScreen({super.key});

  @override
  State<CommandesScreen> createState() => _CommandesScreenState();
}

class _CommandesScreenState extends State<CommandesScreen> {
  // Stepper : 0 = Adresse, 1 = Récapitulatif, 2 = Confirmation
  int _currentStep = 0;

  // Champs formulaire
  final TextEditingController _adresseCtrl = TextEditingController(
    text: MockData.clientTest.localisation ?? '',
  );
  final TextEditingController _telCtrl = TextEditingController(
    text: MockData.clientTest.telephone,
  );
  String _villeSelectionnee = 'Casablanca';

  final List<String> _villes = [
    'Casablanca',
    'Rabat',
    'Marrakech',
    'Agadir',
    'Tanger',
  ];

  // Total commandes mock
  double get _totalCommandes =>
      MockData.commandes.fold(0.0, (sum, c) => sum + c.montantTotal);

  int get _totalArticles =>
      MockData.commandes.fold(0, (sum, c) => sum + c.lignes.length);

  @override
  void dispose() {
    _adresseCtrl.dispose();
    _telCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── TOP APP BAR ──
          _buildTopBar(),

          // ── CONTENU SCROLLABLE ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── STEPPER ──
                  _buildStepper(),

                  const SizedBox(height: 48),

                  // ── FORMULAIRE ADRESSE ──
                  _buildAddressForm(),

                  const SizedBox(height: 32),

                  // ── MODE PAIEMENT ──
                  _buildPaymentCard(),

                  const SizedBox(height: 32),

                  // ── RÉSUMÉ COMMANDES (depuis MockData) ──
                  _buildSummaryCard(),

                  const SizedBox(height: 32),

                  // ── BOUTON CONFIRMER ──
                  _buildConfirmButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // TOP APP BAR
  // ────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      color: AppColors.background,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 24,
        right: 24,
        bottom: 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(Icons.menu,
                      color: AppColors.primary, size: 24),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'FELLah',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          // Avatar client
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.primaryContainer, width: 2),
            ),
            child: ClipOval(
              child: MockData.clientTest.photoUrl != null
                  ? Image.network(
                MockData.clientTest.photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                    Icons.person,
                    color: AppColors.primary),
              )
                  : const Icon(Icons.person, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // STEPPER
  // ────────────────────────────────────────────────────────────
  Widget _buildStepper() {
    final steps = ['Adresse', 'Récapitulatif', 'Confirmation'];

    return Stack(
      alignment: Alignment.center,
      children: [
        // Ligne de fond
        Positioned(
          top: 8,
          left: 0,
          right: 0,
          child: Container(height: 1, color: AppColors.outlineVariant),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(steps.length, (i) {
            final isActive   = i == _currentStep;
            final isDone     = i < _currentStep;
            final isInactive = i > _currentStep;

            return GestureDetector(
              onTap: () => setState(() => _currentStep = i),
              child: Container(
                color: AppColors.background,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    // Dot
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive || isDone
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                      child: isActive
                          ? Center(
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      )
                          : isDone
                          ? const Icon(Icons.check,
                          color: Colors.white, size: 10)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    // Label
                    Text(
                      steps[i].toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: isActive
                            ? AppColors.primary
                            : AppColors.onSurfaceVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // FORMULAIRE ADRESSE
  // ────────────────────────────────────────────────────────────
  Widget _buildAddressForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Adresse de livraison',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 24,
            color: AppColors.primary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 24),

        // ── Adresse complète ──
        _buildFloatingField(
          label: 'Adresse Complète',
          child: TextField(
            controller: _adresseCtrl,
            maxLines: 3,
            style: AppTextStyles.inputText,
            decoration: InputDecoration(
              hintText: 'Numéro de rue, quartier, indications...',
              hintStyle: AppTextStyles.inputHint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // ── Ville + Téléphone ──
        Row(
          children: [
            // Ville
            Expanded(
              child: _buildFloatingField(
                label: 'Ville',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _villeSelectionnee,
                    isExpanded: true,
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                    style: AppTextStyles.inputText,
                    icon: const Icon(Icons.expand_more,
                        color: AppColors.outline),
                    onChanged: (v) =>
                        setState(() => _villeSelectionnee = v!),
                    items: _villes
                        .map((v) => DropdownMenuItem(
                      value: v,
                      child: Text(v),
                    ))
                        .toList(),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Téléphone
            Expanded(
              child: _buildFloatingField(
                label: 'Téléphone',
                child: TextField(
                  controller: _telCtrl,
                  keyboardType: TextInputType.phone,
                  style: AppTextStyles.inputText,
                  decoration: InputDecoration(
                    hintStyle: AppTextStyles.inputHint,
                    border: InputBorder.none,
                    contentPadding:
                    const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Champ avec label flottant au-dessus (style HTML)
  Widget _buildFloatingField({
    required String label,
    required Widget child,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
        Positioned(
          top: -10,
          left: 16,
          child: Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              label.toUpperCase(),
              style: GoogleFonts.workSans(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────
  // MODE PAIEMENT
  // ────────────────────────────────────────────────────────────
  Widget _buildPaymentCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mode de Paiement',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: const Border(
                left: BorderSide(color: AppColors.primary, width: 4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icône
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.payments_outlined,
                      color: AppColors.primaryContainer, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paiement à la livraison',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Réglez en espèces lors de la réception',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle,
                    color: AppColors.primary, size: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // RÉSUMÉ COMMANDES (depuis MockData)
  // ────────────────────────────────────────────────────────────
  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.shopping_basket_outlined,
              color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Résumé de la commande',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  // Données depuis MockData
                  '${_totalArticles} ARTICLES • ${MockData.commandes.length} COMMANDES',
                  style: GoogleFonts.workSans(
                    fontSize: 11,
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_totalCommandes.toStringAsFixed(2)} DH',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: AppColors.primary,
                ),
              ),
              GestureDetector(
                onTap: () => _showCommandesDetail(),
                child: Row(
                  children: [
                    Text(
                      'DÉTAILS',
                      style: GoogleFonts.workSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Icon(Icons.expand_more,
                        color: AppColors.secondary, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // BOUTON CONFIRMER
  // ────────────────────────────────────────────────────────────
  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          setState(() => _currentStep = 2);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Commande confirmée !',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: Colors.white)),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: AppColors.primary.withOpacity(0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Confirmer la commande',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward, color: Colors.white, size: 22),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // BOTTOM SHEET : détail commandes depuis MockData
  // ────────────────────────────────────────────────────────────
  void _showCommandesDetail() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Détail des commandes',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            ...MockData.commandes.map((cmd) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cmd.numero,
                          style: AppTextStyles.titleSmall,
                        ),
                        Text(
                          '${cmd.lignes.length} article(s) • ${cmd.fellah?.nom}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${cmd.montantTotal.toStringAsFixed(2)} DH',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.primary,
                        ),
                      ),
                      _statutBadge(cmd.statut),
                    ],
                  ),
                ],
              ),
            )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('TOTAL',
                    style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface)),
                Text(
                  '${_totalCommandes.toStringAsFixed(2)} DH',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statutBadge(StatutCommande statut) {
    Color bg;
    Color fg;
    String label;
    switch (statut) {
      case StatutCommande.EN_ATTENTE:
        bg = AppColors.statusPendingBg;
        fg = AppColors.statusPendingFg;
        label = 'En attente';
        break;
      case StatutCommande.ACCEPTEE:
        bg = AppColors.statusConfirmedBg;
        fg = AppColors.statusConfirmedFg;
        label = 'Acceptée';
        break;
      case StatutCommande.LIVREE:
        bg = AppColors.statusDeliveredBg;
        fg = AppColors.statusDeliveredFg;
        label = 'Livrée';
        break;
      case StatutCommande.REFUSEE:
        bg = AppColors.statusCancelledBg;
        fg = AppColors.statusCancelledFg;
        label = 'Refusée';
        break;
      case StatutCommande.EXPEDIEE:
        // TODO: Handle this case.
        throw UnimplementedError();
      case StatutCommande.ANNULEE:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: GoogleFonts.workSans(
              fontSize: 10, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}