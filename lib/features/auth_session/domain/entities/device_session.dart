import 'package:equatable/equatable.dart';

class DeviceSession extends Equatable {
  const DeviceSession({
    required this.id,
    required this.name,
    this.createdAt,
    this.lastUsedAt,
  });

  final String id;
  final String name;
  final DateTime? createdAt;
  final DateTime? lastUsedAt;

  @override
  List<Object?> get props => [id, name, createdAt, lastUsedAt];
}
