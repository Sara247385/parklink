import '../../app/config/app_config.dart';

enum VehicleStatus { active, inactive }

/// The only thing printed on the sticker. The token is random (>=128 bits)
/// and maps to a vehicle on the server only (FR-8, FR-16).
class QrToken {
  const QrToken({required this.token, required this.shortCode, required this.createdAt});

  final String token;
  final String shortCode; // separate server-issued code for manual entry
  final DateTime createdAt;

  String get scanUrl => '${AppConfig.scanBaseUrl}$token';

  factory QrToken.fromJson(Map<String, dynamic> j) => QrToken(
        token: j['token'] as String,
        shortCode: j['short_code'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  Map<String, dynamic> toJson() =>
      {'token': token, 'short_code': shortCode, 'created_at': createdAt.toIso8601String()};
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.plate,
    required this.make,
    required this.model,
    required this.color,
    this.status = VehicleStatus.active,
    this.qr,
    this.photoUrl,
  });

  final String id;
  final String plate;
  final String make;
  final String model;
  final String color;
  final VehicleStatus status;
  final QrToken? qr;
  final String? photoUrl; // optional, owner-chosen (FR-11)

  bool get isActive => status == VehicleStatus.active && qr != null;

  /// Last 3 plate characters – the most the public scan page ever shows.
  String get plateTail {
    final p = plate.replaceAll(RegExp(r'[\s-]'), '');
    return p.length <= 3 ? p : p.substring(p.length - 3);
  }

  Vehicle copyWith({VehicleStatus? status, QrToken? qr}) => Vehicle(
        id: id,
        plate: plate,
        make: make,
        model: model,
        color: color,
        status: status ?? this.status,
        qr: qr ?? this.qr,
        photoUrl: photoUrl,
      );

  factory Vehicle.fromJson(Map<String, dynamic> j) => Vehicle(
        id: j['id'] as String,
        plate: j['plate'] as String,
        make: j['make'] as String,
        model: j['model'] as String,
        color: j['color'] as String,
        status: VehicleStatus.values.byName(j['status'] as String),
        photoUrl: j['photo_url'] as String?,
        qr: j['qr'] == null ? null : QrToken.fromJson(j['qr'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'plate': plate,
        'make': make,
        'model': model,
        'color': color,
        'status': status.name,
        'qr': qr?.toJson(),
        'photo_url': photoUrl,
      };
}
