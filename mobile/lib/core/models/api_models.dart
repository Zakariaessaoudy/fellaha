class Category {
  final int id;
  final String name;
  final String? icon;

  Category({required this.id, required this.name, this.icon});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: asInt(json['id']),
    name: '${json['nom'] ?? json['name'] ?? 'Catégorie'}',
    icon: json['icone']?.toString() ?? json['icon']?.toString(),
  );
}

class ProductPhoto {
  final String url;
  final bool main;

  ProductPhoto({required this.url, required this.main});

  factory ProductPhoto.fromJson(Map<String, dynamic> json) => ProductPhoto(
    url: '${json['url'] ?? ''}',
    main: json['principale'] == true || json['main'] == true,
  );
}

class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String unit;
  final int quantity;
  final String status;
  final int? fellahId;
  final String? fellahName;
  final int? categoryId;
  final String? categoryName;
  final List<ProductPhoto> photos;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.unit,
    required this.quantity,
    required this.status,
    required this.photos,
    this.fellahId,
    this.fellahName,
    this.categoryId,
    this.categoryName,
  });

  String? get imageUrl {
    if (photos.isEmpty) return null;
    final main = photos.where((photo) => photo.main).firstOrNull;
    return (main ?? photos.first).url;
  }

  bool get isActive => status == 'ACTIF' || status == 'ACTIVE';

  factory Product.fromJson(Map<String, dynamic> json) {
    final photoJson = asList(json['photos']);
    return Product(
      id: asInt(json['id']),
      name: '${json['nom'] ?? json['name'] ?? 'Produit'}',
      description: '${json['description'] ?? ''}',
      price: asDouble(json['prix'] ?? json['price']),
      unit: '${json['unite'] ?? json['unit'] ?? 'KG'}',
      quantity: asInt(json['quantiteDisponible'] ?? json['quantity']),
      status: '${json['statut'] ?? json['status'] ?? ''}'.toUpperCase(),
      fellahId: asNullableInt(json['fellahId']),
      fellahName: json['nomFellah']?.toString(),
      categoryId: asNullableInt(json['categorieId']),
      categoryName: json['nomCategorie']?.toString(),
      photos: photoJson
          .whereType<Map>()
          .map((entry) => ProductPhoto.fromJson(entry.cast<String, dynamic>()))
          .where((photo) => photo.url.isNotEmpty)
          .toList(),
    );
  }
}

class Cart {
  final List<CartLine> lines;
  final double total;
  final int count;

  Cart({required this.lines, required this.total, required this.count});

  factory Cart.fromJson(Map<String, dynamic> json) {
    final lines = asList(json['lignes'])
        .whereType<Map>()
        .map((entry) => CartLine.fromJson(entry.cast<String, dynamic>()))
        .toList();
    return Cart(
      lines: lines,
      total: asDouble(json['total']),
      count: asInt(json['nombreArticles'] ?? lines.length),
    );
  }
}

class CartLine {
  final int id;
  final int productId;
  final String productName;
  final String? photoUrl;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  CartLine({
    required this.id,
    required this.productId,
    required this.productName,
    required this.photoUrl,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
    id: asInt(json['id']),
    productId: asInt(json['produitId']),
    productName: '${json['nomProduit'] ?? 'Produit'}',
    photoUrl: json['photoPrincipale']?.toString(),
    unitPrice: asDouble(json['prixUnitaire']),
    quantity: asInt(json['quantite']),
    subtotal: asDouble(json['sousTotal']),
  );
}

class Order {
  final int id;
  final String number;
  final String status;
  final double total;
  final String address;
  final String city;
  final String? clientName;
  final String? fellahName;
  final DateTime? createdAt;
  final List<OrderLine> lines;

  Order({
    required this.id,
    required this.number,
    required this.status,
    required this.total,
    required this.address,
    required this.city,
    required this.lines,
    this.clientName,
    this.fellahName,
    this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: asInt(json['id']),
    number: '${json['numero'] ?? '#${json['id'] ?? ''}'}',
    status: '${json['statut'] ?? ''}'.toUpperCase(),
    total: asDouble(json['montantTotal'] ?? json['total']),
    address: '${json['adresseLivraison'] ?? ''}',
    city: '${json['villeLivraison'] ?? ''}',
    clientName: json['nomClient']?.toString(),
    fellahName: json['nomFellah']?.toString(),
    createdAt: DateTime.tryParse('${json['dateCreation'] ?? ''}'),
    lines: asList(json['lignes'])
        .whereType<Map>()
        .map((entry) => OrderLine.fromJson(entry.cast<String, dynamic>()))
        .toList(),
  );
}

class OrderLine {
  final int productId;
  final String productName;
  final String? photoUrl;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  OrderLine({
    required this.productId,
    required this.productName,
    required this.photoUrl,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: asInt(json['produitId']),
    productName: '${json['nomProduit'] ?? 'Produit'}',
    photoUrl: json['photoPrincipale']?.toString(),
    unitPrice: asDouble(json['prixUnitaire']),
    quantity: asInt(json['quantite']),
    subtotal: asDouble(json['sousTotal']),
  );
}

class UserProfile {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String location;
  final String description;
  final String? photoUrl;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.location,
    required this.description,
    this.photoUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: asInt(json['id']),
    name: '${json['nom'] ?? json['fullName'] ?? ''}',
    email: '${json['email'] ?? ''}',
    phone: '${json['telephone'] ?? ''}',
    role: '${json['role'] ?? ''}'.toUpperCase(),
    location: '${json['localisation'] ?? ''}',
    description: '${json['description'] ?? ''}',
    photoUrl: json['photoUrl']?.toString(),
  );
}

List<dynamic> pageItems(dynamic data) {
  if (data is List) return data;
  if (data is Map) {
    final content = data['content'] ?? data['items'] ?? data['data'];
    if (content is List) return content;
  }
  return const [];
}

List<dynamic> asList(dynamic value) => value is List ? value : const [];

int asInt(dynamic value) => asNullableInt(value) ?? 0;

int? asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value');
}

double asDouble(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}
