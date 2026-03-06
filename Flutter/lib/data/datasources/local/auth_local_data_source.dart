import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_delivery_app/data/models/local/auth_session_hive_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveSession(AuthSessionHiveModel session);
  AuthSessionHiveModel? getSession();
  String? getValidToken();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const String boxName = 'auth_session_box';
  static const String sessionKey = 'current_session';

  final Box<AuthSessionHiveModel> box;

  AuthLocalDataSourceImpl(this.box);

  @override
  Future<void> saveSession(AuthSessionHiveModel session) async {
    await box.put(sessionKey, session);
  }

  @override
  AuthSessionHiveModel? getSession() {
    final session = box.get(sessionKey);
    if (session != null && session.isValid) {
      return session;
    }
    return null;
  }

  @override
  String? getValidToken() {
    return getSession()?.token;
  }

  @override
  Future<void> clearSession() async {
    await box.delete(sessionKey);
  }
}

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl(
      Hive.box<AuthSessionHiveModel>(AuthLocalDataSourceImpl.boxName));
});
