enum DeliveryStatus {
  confirmed,
  preparing,
  onTheWay,
  nearby,
  delivered,
}

extension DeliveryStatusLabel on DeliveryStatus {
  String get label => switch (this) {
        DeliveryStatus.confirmed => 'Pedido confirmado',
        DeliveryStatus.preparing => 'Preparando pedido',
        DeliveryStatus.onTheWay => 'Saiu para entrega',
        DeliveryStatus.nearby => 'Motoboy chegando',
        DeliveryStatus.delivered => 'Entregue',
      };
}

class Delivery {
  const Delivery({
    required this.orderId,
    required this.productName,
    required this.status,
    required this.courierName,
  });

  final String orderId;
  final String productName;
  final DeliveryStatus status;
  final String courierName;
}
