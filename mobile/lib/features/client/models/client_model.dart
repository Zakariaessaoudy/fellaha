class Client {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl; // Récupéré depuis le backend (Utilisateur.photoUrl)
  final int nombreCommandes; // Récupéré via JSON (Utilisateur.recoit.length)

  Client({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.photoUrl,
    required this.nombreCommandes,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['nom'], // Mappé sur "nom" de ta classe Utilisateur
      email: json['email'],
      phone: json['telephone'], // Mappé sur "telephone"
      photoUrl: json['photoUrl'] ?? 'https://via.placeholder.com/150',
      nombreCommandes: json['nombreCommandes'] ?? 0,
    );
  }
}