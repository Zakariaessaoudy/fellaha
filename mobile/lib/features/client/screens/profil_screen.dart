import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:fellaha/models/user_model.dart'; // Exemple d'importation de ton model
/*
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color accentGreen = Color(0xFF98EE99);
  static const Color bgLight = Color(0xFFF1F8F1);

  bool showUserInfo = false;
  bool showHistory = false;

  // --- DONNÉES SIMULÉES ---
  final Map<String, String> currentUser = {
    "id": "USR-2026",
    "name": "Ahmed Youssef",
    "email": "ahmed.y@fellah.ma",
    "telephone": "+212 600-000000",
    "photo": "https://via.placeholder.com/150",
  };

  final List<Map<String, dynamic>> userOrdersJson = [
    {"id": "CMD-882", "date": "12/04/2026", "total": "240 DH", "status": "Livré"},
    {"id": "CMD-910", "date": "02/05/2026", "total": "150 DH", "status": "En préparation"},
  ];

  void _pickNewProfileImage() {
    print("Action : Modifier l'image pour ${currentUser['id']}");
  }

  @override
  Widget build(BuildContext context) {
    // --- APPEL DE DONNÉES DEPUIS MODELS (À DECOMMENTER LORS DE LA CONNEXION BACKEND) ---
    /*
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user; // Ton model User

    // Remplacer les variables statiques par :
    // String name = user.displayName;
    // int orderTotal = user.orders.length;
    */

    // Calcul du nombre de commandes pour le badge
    int totalOrdersCount = userOrdersJson.length;

    return Scaffold(
      backgroundColor: bgLight,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderWithEdit(),

            const SizedBox(height: 15),

            // --- BADGE NOMBRE DE COMMANDES ---
            _buildOrderCountBadge(totalOrdersCount),

            const SizedBox(height: 10),

            _buildInteractiveSection(
              icon: Icons.person_outline,
              title: "Mes informations",
              isOpen: showUserInfo,
              onTap: () => setState(() => showUserInfo = !showUserInfo),
              child: _buildUserDetailList(),
            ),

            _buildInteractiveSection(
              icon: Icons.history,
              title: "Historique des commandes",
              isOpen: showHistory,
              onTap: () => setState(() => showHistory = !showHistory),
              child: _buildOrdersHistoryList(),
            ),

            _buildStaticMenu(),
          ],
        ),
      ),
    );
  }



  Widget _buildHeaderWithEdit() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 200,
          decoration: const BoxDecoration(
            color: primaryGreen,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 40),
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  backgroundImage: NetworkImage(currentUser['photo']!),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _pickNewProfileImage, //[cite: 3]
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: accentGreen, shape: BoxShape.circle),
                      child: const Icon(Icons.edit, size: 18, color: primaryGreen),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              currentUser['name']!,
              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }



  Widget _buildInteractiveSection({required IconData icon, required String title, required bool isOpen, required VoidCallback onTap, required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          ListTile(
            onTap: onTap,
            leading: Icon(icon, color: primaryGreen),
            title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
            trailing: Icon(isOpen ? Icons.expand_less : Icons.expand_more, color: Colors.grey),
          ),
          if (isOpen) Padding(padding: const EdgeInsets.all(15), child: child),
        ],
      ),
    );
  }

  Widget _buildUserDetailList() {
    return Column(
      children: [
        _buildInfoRow("Nom complet", currentUser['name']!),
        _buildInfoRow("Email", currentUser['email']!),
        _buildInfoRow("Téléphone", currentUser['telephone']!),
      ],
    );
  }

  Widget _buildOrdersHistoryList() {
    return Column(
      children: userOrdersJson.map((order) {
        return Card(
          elevation: 0,
          color: bgLight,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text("Commande #${order['id']}", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${order['date']} - ${order['status']}"),
            trailing: Text(order['total'], style: const TextStyle(color: primaryGreen, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // Widget pour afficher le nombre de commandes
  Widget _buildOrderCountBadge(int count) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Text(
            "$count Commandes effectuées",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStaticMenu() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
      child: Column(
        children: [
          const ListTile(leading: Icon(Icons.notifications_none, color: primaryGreen), title: Text("Notifications")),
          const Divider(indent: 50),
          const ListTile(leading: Icon(Icons.logout, color: Colors.red), title: Text("Se déconnecter", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}*/
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/commande_model.dart';
import '../services/auth_service.dart';
import '../services/commande_service.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});
  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  static const Color primary     = Color(0xFF1B5E20);
  static const Color accentGreen = Color(0xFF98EE99);
  static const Color bg          = Color(0xFFF1F8F1);

  bool _isLoading   = true;
  bool _showInfo    = true;
  bool _showHistory = false;

  Map<String, dynamic>? _userData;
  List<Commande> _commandes = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        AuthService.getProfile(),
        CommandeService.mesCommandes(),
      ]);
      setState(() {
        _userData  = results[0] as Map<String, dynamic>;
        _commandes = results[1] as List<Commande>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          backgroundColor: bg,
          body: Center(
              child: CircularProgressIndicator(color: primary)));
    }

    final name     = _userData?['nom']      ?? 'Utilisateur';
    final email    = _userData?['email']    ?? '';
    final phone    = _userData?['telephone'] ?? '';
    final photoUrl = _userData?['photoUrl'] ?? '';
    final role     = _userData?['role']     ?? 'CLIENT';

    return Scaffold(
      backgroundColor: bg,
      body: RefreshIndicator(
        onRefresh: _loadAll,
        color: primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(children: [
            _buildHeader(name, role, photoUrl),
            const SizedBox(height: 20),
            _buildStatsBadge(),
            const SizedBox(height: 12),
            _buildSection(
              icon: Icons.person_outline,
              title: 'Mes informations',
              isOpen: _showInfo,
              onTap: () => setState(() => _showInfo = !_showInfo),
              child: Column(children: [
                _infoRow('Nom', name),
                _infoRow('Email', email),
                _infoRow('Téléphone', phone),
                _infoRow('Rôle', role),
              ]),
            ),
            const SizedBox(height: 8),
            _buildSection(
              icon: Icons.history,
              title: 'Historique des commandes',
              isOpen: _showHistory,
              onTap: () =>
                  setState(() => _showHistory = !_showHistory),
              child: _commandes.isEmpty
                  ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Aucune commande pour le moment',
                    style: GoogleFonts.workSans(
                        color: Colors.grey)),
              )
                  : Column(
                  children: _commandes
                      .map((c) => _commandeRow(c))
                      .toList()),
            ),
            const SizedBox(height: 8),
            _buildMenu(),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }

  Widget _buildHeader(String name, String role, String photo) {
    return Stack(alignment: Alignment.center, children: [
      Container(
        height: 220,
        decoration: const BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
        ),
      ),
      Column(children: [
        const SizedBox(height: 50),
        CircleAvatar(
          radius: 55,
          backgroundColor: Colors.white,
          child: CircleAvatar(
            radius: 52,
            backgroundColor: const Color(0xFFE4F1E5),
            backgroundImage:
            photo.isNotEmpty ? NetworkImage(photo) : null,
            child: photo.isEmpty
                ? const Text('🌿', style: TextStyle(fontSize: 36))
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(name,
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        Text(role,
            style: GoogleFonts.workSans(
                color: accentGreen,
                fontSize: 13,
                letterSpacing: 1.2)),
      ]),
    ]);
  }

  Widget _buildStatsBadge() {
    final livrees  = _commandes.where((c) => c.statut == StatutCommande.LIVREE).length;
    final enCours  = _commandes.where((c) =>
    c.statut == StatutCommande.EN_ATTENTE ||
        c.statut == StatutCommande.ACCEPTEE ||
        c.statut == StatutCommande.EXPEDIEE).length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(_commandes.length.toString(), 'Total'),
          _divider(),
          _statItem(enCours.toString(), 'En cours'),
          _divider(),
          _statItem(livrees.toString(), 'Livrées'),
        ],
      ),
    );
  }

  Widget _statItem(String val, String label) => Column(children: [
    Text(val,
        style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primary)),
    Text(label,
        style:
        const TextStyle(color: Colors.grey, fontSize: 12)),
  ]);

  Widget _divider() =>
      Container(width: 1, height: 30, color: Colors.grey[200]);

  Widget _buildSection({
    required IconData icon,
    required String title,
    required bool isOpen,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: primary),
          title: Text(title,
              style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold)),
          trailing:
          Icon(isOpen ? Icons.expand_less : Icons.expand_more),
        ),
        if (isOpen)
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child),
      ]),
    );
  }

  Widget _commandeRow(Commande c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.numero,
                style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: primary)),
            if (c.dateCreation != null)
              Text(
                '${c.dateCreation!.day}/${c.dateCreation!.month}/${c.dateCreation!.year}',
                style: GoogleFonts.workSans(
                    fontSize: 11, color: Colors.grey),
              ),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${c.montantTotal.toStringAsFixed(2)} DH',
                style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold,
                    color: primary,
                    fontSize: 13)),
            _statutPill(c.statut),
          ]),
        ],
      ),
    );
  }

  Widget _statutPill(StatutCommande s) {
    late Color bg, fg;
    late String label;
    switch (s) {
      case StatutCommande.EN_ATTENTE:
        bg = const Color(0xFFFFF8E1); fg = const Color(0xFFF57F17);
        label = 'En attente'; break;
      case StatutCommande.ACCEPTEE:
        bg = const Color(0xFFE8F5E9); fg = primary;
        label = 'Acceptée'; break;
      case StatutCommande.EXPEDIEE:
        bg = const Color(0xFFE3F2FD); fg = const Color(0xFF1565C0);
        label = 'Expédiée'; break;
      case StatutCommande.LIVREE:
        bg = const Color(0xFFE8F5E9); fg = primary;
        label = 'Livrée'; break;
      case StatutCommande.ANNULEE:
        bg = const Color(0xFFFFEBEE); fg = Colors.red;
        label = 'Annulée'; break;
      case StatutCommande.REFUSEE:
        bg = const Color(0xFFFFEBEE); fg = Colors.red;
        label = 'Refusée'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration:
      BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: GoogleFonts.workSans(
              fontSize: 10, fontWeight: FontWeight.bold, color: fg)),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    ),
  );

  Widget _buildMenu() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 20),
    decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20)),
    child: Column(children: [
      const ListTile(
        leading:
        Icon(Icons.notifications_none, color: primary),
        title: Text('Notifications'),
        trailing: Icon(Icons.chevron_right),
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text('Se déconnecter',
            style: TextStyle(
                color: Colors.red, fontWeight: FontWeight.bold)),
        onTap: () async {
          await AuthService.logout();
          if (mounted)
            Navigator.pushReplacementNamed(context, '/login');
        },
      ),
    ]),
  );
}