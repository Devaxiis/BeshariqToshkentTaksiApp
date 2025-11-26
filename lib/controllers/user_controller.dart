import '../models/user_model.dart';
import '../services/user_preferences.dart';

class UserController {
  // Singleton pattern
  static final UserController _instance = UserController._internal();
  factory UserController() => _instance;
  UserController._internal();

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  // User ma'lumotlarini yuklash
  Future<UserModel?> loadUser() async {
    _currentUser = await UserPreferences.getUser();
    return _currentUser;
  }

  // User saqlangan yoki yo'qligini tekshirish
  Future<bool> checkUserExists() async {
    return await UserPreferences.hasUser();
  }

  // Yangi user saqlash
  Future<bool> saveUser({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    final user = UserModel(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
    );
    
    final success = await UserPreferences.saveUser(user);
    if (success) {
      _currentUser = user;
    }
    return success;
  }

  // User ma'lumotlarini yangilash
  Future<bool> updateUser({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    return await saveUser(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
    );
  }

  // Logout - user ma'lumotlarini o'chirish
  Future<bool> logout() async {
    final success = await UserPreferences.clearUser();
    if (success) {
      _currentUser = null;
    }
    return success;
  }
}
