// lib/features/client/screens/commandes_screen.dart

// lib/features/client/screens/commandes_screen.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/commande_model.dart';
import '../services/commande_service.dart';

class CommandesScreen extends StatefulWidget {
  const CommandesScreen({super.key});
  @override
  State<CommandesScreen> createState() => _CommandesScreenState();
}

class _CommandesScreenState extends State<CommandesScreen> {
  static const Color primary = Color(0xFF1B5E20);
  static const Color bg = Color(0xFFF0FDF1);

  List<Commande> _commandes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await CommandeService.mesCommandes();
      setState(() {
        _commandes = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _annuler(Commande c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Annuler la commande',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Annuler la commande ${c.numero} ?',
          style: GoogleFonts.workSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await CommandeService.annuler(c.id);
      _snack('Commande annulée');
      _load();
    } on DioException catch (e) {
      _snack(e.response?.data?['message'] ?? 'Erreur', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Mes Commandes',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: const Color(0xFF131E17),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: primary),
            onPressed: _load,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primary))
          : _error != null
          ? _buildError()
          : _commandes.isEmpty
          ? _buildEmpty()
          : RefreshIndicator(
              onRefresh: _load,
              color: primary,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _commandes.length,
                itemBuilder: (_, i) => _card(_commandes[i]),
              ),
            ),
    );
  }

  Widget _card(Commande c) {
    final canCancel = c.statut == StatutCommande.EN_ATTENTE;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.04),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.numero,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: primary,
                      ),
                    ),
                    Text(
                      _fmt(c.dateCreation),
                      style: GoogleFonts.workSans(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                _badge(c.statut),
              ],
            ),
          ),

          // ── Lignes produits ──
          ...c.lignes.map((l) {
            final String nomProduit =
                l.produit?.nom ?? l.nomProduit ?? 'Produit inconnu';

            // ✅ 1. Cherche l'URL dans la liste d'objets Photos du produit complet
            // ✅ 2. Si nul, se rabat sur l'URL directe extraite à la racine de la ligne (urlPhotoProduit)
            final String? urlPhoto =
                (l.produit?.photos != null && l.produit!.photos.isNotEmpty)
                ? l.produit!.photos.first.url
                : l.urlPhotoProduit;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // ── BLOC PHOTO PRODUT CORRIGÉ ──
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (urlPhoto != null && urlPhoto.trim().isNotEmpty)
                        ? Image.network(
                            urlPhoto,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            // Évite les plantages si l'URL réseau est invalide ou corrompue
                            errorBuilder: (_, __, ___) => _placeholder(),
                          )
                        : _placeholder(), // Image par défaut (feuille/légume) si aucune photo
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nomProduit,
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'x${l.quantite} × ${l.prixUnitaire.toStringAsFixed(2)} DH',
                          style: GoogleFonts.workSans(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${l.sousTotal.toStringAsFixed(2)} DH',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: primary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 1),

          // ── Footer ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${c.adresseLivraison}, ${c.villeLivraison}',
                              style: GoogleFonts.workSans(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        if (c.fellah != null)
                          Row(
                            children: [
                              const Icon(
                                Icons.store_outlined,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                c.fellah!.nom,
                                style: GoogleFonts.workSans(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    Text(
                      '${c.montantTotal.toStringAsFixed(2)} DH',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: primary,
                      ),
                    ),
                  ],
                ),
                // Motif refus
                if (c.motifRefus != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.red.shade400,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Motif : ${c.motifRefus}',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Bouton annuler
                if (canCancel) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _annuler(c),
                      icon: const Icon(
                        Icons.cancel_outlined,
                        color: Colors.red,
                        size: 18,
                      ),
                      label: const Text(
                        'Annuler la commande',
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(StatutCommande s) {
    late Color bg, fg;
    late String label;
    late IconData icon;
    switch (s) {
      case StatutCommande.EN_ATTENTE:
        bg = const Color(0xFFFFF8E1);
        fg = const Color(0xFFF57F17);
        label = 'En attente';
        icon = Icons.hourglass_empty;
        break;
      case StatutCommande.ACCEPTEE:
        bg = const Color(0xFFE8F5E9);
        fg = primary;
        label = 'Acceptée';
        icon = Icons.check_circle_outline;
        break;
      case StatutCommande.EXPEDIEE:
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF1565C0);
        label = 'Expédiée';
        icon = Icons.local_shipping_outlined;
        break;
      case StatutCommande.LIVREE:
        bg = const Color(0xFFE8F5E9);
        fg = primary;
        label = 'Livrée';
        icon = Icons.done_all;
        break;
      case StatutCommande.ANNULEE:
        bg = const Color(0xFFFFEBEE);
        fg = Colors.red;
        label = 'Annulée';
        icon = Icons.cancel_outlined;
        break;
      case StatutCommande.REFUSEE:
        bg = const Color(0xFFFFEBEE);
        fg = Colors.red;
        label = 'Refusée';
        icon = Icons.block;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.workSans(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: const Color(0xFFE4F1E5),
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Center(child: Text('🌿', style: TextStyle(fontSize: 20))),
  );

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('📦', style: TextStyle(fontSize: 56)),
        const SizedBox(height: 16),
        Text(
          'Aucune commande pour le moment',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
      ],
    ),
  );

  Widget _buildError() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.wifi_off, size: 48, color: primary),
        const SizedBox(height: 12),
        Text(
          _error ?? '',
          textAlign: TextAlign.center,
          style: GoogleFonts.workSans(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _load,
          style: ElevatedButton.styleFrom(backgroundColor: primary),
          child: const Text('Réessayer', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _snack(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red : primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
}
