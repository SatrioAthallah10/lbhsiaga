import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class AuthSessionHiveModel extends HiveObject {
  @HiveField(0)
  final String token;

  @HiveField(1)
  final String driverId;

  @HiveField(2)
  final int expiresAt;

  AuthSessionHiveModel({
    required this.token,
    required this.driverId,
    required this.expiresAt,
  });

  bool get isValid => DateTime.now().millisecondsSinceEpoch < expiresAt;
}

class AuthSessionHiveModelAdapter extends TypeAdapter<AuthSessionHiveModel> {
  @override
  final int typeId = 0;

  @override
  AuthSessionHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AuthSessionHiveModel(
      token: fields[0] as String,
      driverId: fields[1] as String,
      expiresAt: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, AuthSessionHiveModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.token)
      ..writeByte(1)
      ..write(obj.driverId)
      ..writeByte(2)
      ..write(obj.expiresAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSessionHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
