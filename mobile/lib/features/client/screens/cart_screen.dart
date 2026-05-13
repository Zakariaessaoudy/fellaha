// lib/features/client/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/features/farmer/screens/Product.dart';

import '../models/cart_item_model.dart';
import '../models/mock_data.dart';


class CartScreen extends StatefulWidget {
  final Produit? produit;
  const CartScreen({super.key,  this.produit});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // ✅ MockData au lieu de CartItem hardcodés
  late List<CartItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(MockData.panierTest);
  }

  double get _total =>
      _items.fold(0, (sum, item) => sum + item.sousTotal); // ✅ sousTotal getter

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      appBar: AppBar(
        title: Text(
          "Mon Panier",
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: const Color(0xFF131E17),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF131E17)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _items.isEmpty ? null : () => setState(() => _items.clear()),
          ),
        ],
      ),
      body: _items.isEmpty
          ? _buildEmptyState()
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              itemCount: _items.length,
              itemBuilder: (context, index) =>
                  _buildCartCard(_items[index], index),
            ),
          ),
          _buildCheckoutSection(),
        ],
      ),
    );
  }

  // ── CARTE PRODUIT ─────────────────────────────────
  Widget _buildCartCard(CartItem item, int index) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _removeItem(index),
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF1B6D24).withOpacity(0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Image produit ──
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: item.image.isNotEmpty
                  ? Image.network(
                item.image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imagePlaceholder(),
              )
                  : _imagePlaceholder(),
            ),

            const SizedBox(width: 14),

            // ── Détails ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nom,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: const Color(0xFF131E17),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 12, color: Color(0xFF717A6D)),
                      const SizedBox(width: 3),
                      Text(
                        item.fellah,
                        style: GoogleFonts.workSans(
                          color: const Color(0xFF717A6D),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${item.prix.toStringAsFixed(2)} DH/${item.unite}",
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF1B5E20),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        "${item.sousTotal.toStringAsFixed(2)} DH",
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF00450D),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // ── Sélecteur quantité ──
            Column(
              children: [
                _qtyBtn(Icons.add, () {
                  setState(() {
                    // ✅ item.produit.quantiteDisponible accessible via CartItem
                    if (item.quantite < item.produit.quantiteDisponible) {
                      item.quantite++;
                    }
                  });
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    "${item.quantite}",
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                _qtyBtn(Icons.remove, () {
                  setState(() {
                    if (item.quantite > 1) item.quantite--;
                  });
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFE4F1E5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Text('🌿', style: TextStyle(fontSize: 28)),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF7EB),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: const Color(0xFF1B6D24)),
      ),
    );
  }

  // ── SECTION CHECKOUT ──────────────────────────────
  Widget _buildCheckoutSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Résumé lignes ──
            ..._items.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${item.nom} × ${item.quantite}",
                        style: GoogleFonts.workSans(
                          fontSize: 13,
                          color: const Color(0xFF41493E),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      "${item.sousTotal.toStringAsFixed(2)} DH",
                      style: GoogleFonts.workSans(
                        fontSize: 13,
                        color: const Color(0xFF41493E),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 24, color: Color(0xFFD9E6DA)),

            // ── Total ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total à payer",
                  style: GoogleFonts.workSans(
                    fontSize: 15,
                    color: const Color(0xFF41493E),
                  ),
                ),
                Text(
                  "${_total.toStringAsFixed(2)} DH",
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1B5E20),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Bouton commander ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: navigation vers checkout
                },
                icon: const Icon(Icons.shopping_cart,
                    color: Colors.white, size: 20),
                label: Text(
                  "Passer la commande",
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: const Color(0xFF1B5E20).withOpacity(0.3),
                ),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── PANIER VIDE ───────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
              color: Color(0xFFEAF7EB),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_basket_outlined,
              size: 64,
              color: Color(0xFF1B6D24),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Votre panier est vide",
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF131E17),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Ajoutez des produits frais du terroir",
            style: GoogleFonts.workSans(
              fontSize: 14,
              color: const Color(0xFF717A6D),
            ),
          ),
        ],
      ),
    );
  }
}