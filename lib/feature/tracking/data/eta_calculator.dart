import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

/// Estimativa simples de demonstração.
/// Em produção, prefira distância/tempo de uma API de rotas e tráfego.
class EtaCalculator {
  const EtaCalculator();

  int estimateMinutes({
    required LatLng courier,
    required LatLng destination,
    double averageSpeedKmh = 20,
    int extraMinutes = 4,
  }) {
    const distance = Distance();
    final meters = distance.as(LengthUnit.Meter, courier, destination);
    final safeSpeed = math.max(averageSpeedKmh, 1);
    final minutes = (meters / 1000 / safeSpeed * 60).ceil();
    return minutes + extraMinutes;
  }
}
