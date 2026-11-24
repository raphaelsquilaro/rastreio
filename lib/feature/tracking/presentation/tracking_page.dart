import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../data/eta_calculator.dart';
import '../domain/delivery.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key});

  static const LatLng _courier = LatLng(-23.5615, -46.6559);
  static const LatLng _destination = LatLng(-23.5680, -46.6485);
  static const List<LatLng> _demoRoute = [
    LatLng(-23.5615, -46.6559),
    LatLng(-23.5632, -46.6542),
    LatLng(-23.5641, -46.6517),
    LatLng(-23.5664, -46.6503),
    LatLng(-23.5680, -46.6485),
  ];

  @override
  Widget build(BuildContext context) {
    const delivery = Delivery(
      orderId: 'PED-2048',
      productName: 'Água mineral • 2 galões',
      status: DeliveryStatus.onTheWay,
      courierName: 'Rafael',
    );
    final eta = const EtaCalculator().estimateMinutes(
      courier: _courier,
      destination: _destination,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F1E9),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.local_shipping_rounded,
                        color: Color(0xFF176B52), size: 27),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Acompanhe seu pedido',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        SizedBox(height: 3),
                        Text('Pedido #PED-2048',
                            style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ajuda',
                    onPressed: () => _showInfo(context),
                    icon: const Icon(Icons.help_outline_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    options: const MapOptions(
                      initialCenter: LatLng(-23.5645, -46.6522),
                      initialZoom: 15.2,
                      interactionOptions: InteractionOptions(
                        flags: InteractiveFlag.all,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.rastreio_entregas',
                      ),
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _demoRoute,
                            strokeWidth: 5,
                            color: const Color(0xFF176B52),
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _courier,
                            width: 58,
                            height: 58,
                            child: _MapPin(
                              icon: Icons.two_wheeler_rounded,
                              color: const Color(0xFF176B52),
                            ),
                          ),
                          Marker(
                            point: _destination,
                            width: 52,
                            height: 58,
                            child: _MapPin(
                              icon: Icons.home_rounded,
                              color: const Color(0xFFE56D42),
                            ),
                          ),
                        ],
                      ),
                      RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution(
                            '© OpenStreetMap contributors',
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    top: 14,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x18000000),
                            blurRadius: 14,
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.circle, size: 9, color: Color(0xFF176B52)),
                          SizedBox(width: 7),
                          Text('Motoboy a caminho',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 18,
                    offset: Offset(0, -5),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Previsão de chegada',
                                style: TextStyle(color: Colors.black54)),
                            const SizedBox(height: 4),
                            Text(
                              '$eta min',
                              style: const TextStyle(
                                fontSize: 34,
                                height: 1.1,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF176B52),
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text('Estimativa demonstrativa',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.black45)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F6F3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.route_rounded,
                            color: Color(0xFF176B52), size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 23,
                        backgroundColor: Color(0xFFE0F1E9),
                        child: Icon(Icons.person_rounded,
                            color: Color(0xFF176B52), size: 27),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rafael',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 16)),
                            SizedBox(height: 3),
                            Text('Entregador • está a caminho',
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 13)),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Contato indisponível na demonstração',
                        onPressed: () => _showInfo(context),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8F7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.inventory_2_outlined,
                            color: Color(0xFF176B52)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(delivery.productName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(delivery.status.label,
                                  style: const TextStyle(
                                      color: Colors.black54, fontSize: 13)),
                            ],
                          ),
                        ),
                        const Icon(Icons.check_circle_rounded,
                            color: Color(0xFF176B52)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demonstração do rastreio'),
        content: const Text(
          'Este MVP usa posições e rota fictícias. Para rastreamento real, '
          'conecte o aplicativo a uma API e receba a localização do entregador '
          'com autorização durante a entrega.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
                color: Color(0x30000000), blurRadius: 8, offset: Offset(0, 3))
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 23),
      ),
    );
  }
}
