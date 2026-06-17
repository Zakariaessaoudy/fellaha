// ── IMPORTS ESSENTIELS ──────────────────
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../dto/panier_dto.dart';
import '../services/panier_service.dart';
import '../services/commande_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  PanierResponseDTO? _panier;
  bool _isLoading = true;
  String? _error;

  // ── VARIABLES DE CONTRÔLE DE SAISIE ─────
  final TextEditingController _adresseCtrl = TextEditingController();
  final TextEditingController _villeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPanier();
  }

  @override
  void dispose() {
    _adresseCtrl.dispose();
    _villeCtrl.dispose();
    super.dispose();
  }

  // ── DIALOGUE POUR DEMANDER L'ADRESSE ──────────────────
  void _afficherDialogueLivraison() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Détails de la livraison 🏡',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 17)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _adresseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Adresse de livraison',
                  hintText: 'ex: 123 Rue Hassan II',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _villeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Ville',
                  hintText: 'ex: Casablanca',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
            onPressed: () {
              Navigator.pop(context);
              _executerPassageCommande();
            },
            child: const Text('Confirmer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── EXÉCUTION DU PASSAGE DE COMMANDE (AJUSTÉ) ──────────────────
  Future<void> _executerPassageCommande() async {
    if (_adresseCtrl.text.trim().isEmpty || _villeCtrl.text.trim().isEmpty) {
      _showSnack('Veuillez remplir l\'adresse et la ville', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Envoi strict des données attendues par le CommandeRequestDTO du backend
      await CommandeService.passerCommande(
        adresseLivraison: _adresseCtrl.text.trim(),
        villeLivraison: _villeCtrl.text.trim(),
      );

      _adresseCtrl.clear();
      _villeCtrl.clear();
      _showSnack('Commande passée avec succès ! 🎉');

      // 2. ✅ NETTOYAGE LOCAL SÉCURISÉ (Évite l'erreur d'arguments du DTO)
      setState(() {
        _panier?.lignes.clear();
        _panier = null; // Force l'affichage de l'état vide ou le rechargement
        _isLoading = false;
      });

      // 3. Retour à l'écran précédent
      if (mounted) {
        Navigator.pop(context, true);
      }

    } on DioException catch (e) {
      setState(() => _isLoading = false);

      String msg = 'Erreur serveur';

      // ✅ Sécurisation du décodage pour Flutter Web
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          msg = e.response!.data['message'] ?? e.response!.data['error'] ?? msg;
        } else if (e.response!.data is String) {
          msg = e.response!.data; // Si le serveur renvoie du texte brut
        }
      } else {
        msg = e.message ?? 'Erreur de connexion au serveur';
      }

      _showSnack(msg, isError: true);
    }
  }

  // ── CHARGEMENT DU PANIER ─────────────────────────
  Future<void> _loadPanier() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final panier = await PanierService.getMonPanier();
      setState(() { _panier = panier; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  // ── MODIFIER QUANTITÉ ─────────────────────────────
  Future<void> _modifierQuantite(int produitId, int nouvelleQuantite) async {
    try {
      final panier = await PanierService.modifierQuantite(
        produitId: produitId,
        quantite: nouvelleQuantite,
      );
      setState(() => _panier = panier);
    } catch (e) {
      _showSnack('Erreur modification: $e', isError: true);
    }
  }

  // ── SUPPRIMER PRODUIT ─────────────────────────────
  Future<void> _supprimerProduit(int produitId) async {
    try {
      final panier = await PanierService.supprimerProduit(produitId: produitId);
      setState(() => _panier = panier);
      _showSnack('Produit retiré du panier');
    } catch (e) {
      _showSnack('Erreur suppression: $e', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF1B5E20),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      appBar: AppBar(
        title: Text("Mon Panier", style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 18, color: const Color(0xFF131E17))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF131E17)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)))
          : _error != null
          ? _buildErrorState()
          : (_panier?.lignes.isEmpty ?? true)
          ? _buildEmptyState()
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _panier!.lignes.length,
              itemBuilder: (context, index) => _buildCartCard(_panier!.lignes[index]),
            ),
          ),
          _buildCheckoutSection(),
        ],
      ),
    );
  }

  // ── CARTE PRODUIT COMPOSANTE ──────────────────
  Widget _buildCartCard(LignePanierDTO ligne) {
    final String? urlImage = ligne.imageProduit;
    final bool hasImage = urlImage != null && urlImage.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1B6D24).withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: hasImage
                ? Image.network(
              urlImage.trim(),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  width: 80,
                  height: 80,
                  color: const Color(0xFFE4F1E5),
                  child: const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                  ),
                );
              },
            )
                : _imagePlaceholder(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              // ✅ CORRIGÉ : Syntaxe correcte pour l'alignement
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ligne.nomProduit,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: const Color(0xFF131E17),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // ✅ CORRIGÉ : Utilisation d'Expanded pour éviter le débordement sur la droite
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${ligne.prixUnitaire.toStringAsFixed(2)} DH${ligne.uniteProduit != null ? '/${ligne.uniteProduit}' : ''}",
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "${ligne.sousTotal.toStringAsFixed(2)} DH",
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF00450D),
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              _qtyBtn(Icons.add, () => _modifierQuantite(ligne.produitId, ligne.quantite + 1)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  "${ligne.quantite}",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              _qtyBtn(Icons.remove, () {
                if (ligne.quantite > 1) {
                  _modifierQuantite(ligne.produitId, ligne.quantite - 1);
                } else {
                  _supprimerProduit(ligne.produitId);
                }
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80, height: 80,
      decoration: BoxDecoration(color: const Color(0xFFE4F1E5), borderRadius: BorderRadius.circular(14)),
      child: const Center(child: Text('🌿', style: TextStyle(fontSize: 24))),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: const Color(0xFFEAF7EB), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 16, color: const Color(0xFF1B6D24)),
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total à payer", style: GoogleFonts.workSans(fontSize: 15)),
                Text(
                  "${(_panier?.montantTotal ?? 0).toStringAsFixed(2)} DH",
                  style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: (_panier == null || _panier!.lignes.isEmpty || _isLoading)
                    ? null
                    : () => _afficherDialogueLivraison(),
                icon: const Icon(Icons.check_circle, color: Colors.white),
                label: Text(
                  _isLoading ? "Traitement..." : "Passer la commande",
                  style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() => const Center(child: Text("Votre panier est vide 🌿"));
  Widget _buildErrorState() => const Center(child: Text("Erreur de chargement du panier."));
}