enum OrderStatus { enAttente, acceptee, livree, annulee }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.enAttente:
        return 'En attente';
      case OrderStatus.acceptee:
        return 'Acceptée';
      case OrderStatus.livree:
        return 'Livrée';
      case OrderStatus.annulee:
        return 'Annulée';
    }
  }

  String get apiValue {
    switch (this) {
      case OrderStatus.enAttente:
        return 'pending';
      case OrderStatus.acceptee:
        return 'accepted';
      case OrderStatus.livree:
        return 'delivered';
      case OrderStatus.annulee:
        return 'cancelled';
    }
  }
}

extension OrderStatusHelpers on OrderStatus {
  static OrderStatus fromApi(String value) {
    switch (value.toLowerCase()) {
      case 'accepted':
      case 'acceptee':
      case 'acceptée':
      case 'confirmee':
      case 'confirmed':
        return OrderStatus.acceptee;
      case 'delivered':
      case 'livree':
      case 'livrée':
      case 'expediee':
      case 'expédiée':
        return OrderStatus.livree;
      case 'cancelled':
      case 'annulee':
      case 'annulée':
      case 'refusee':
      case 'refusée':
        return OrderStatus.annulee;
      default:
        return OrderStatus.enAttente;
    }
  }
}
