class AuthService {
  // Use IN-MEMORY storage for Simulation (No SharedPrefs/Plugins needed)
  static bool _isLoggedIn = false;
  static String? _userEmail;
  static String? _userPhone;

  static Future<bool> isLoggedIn() async {
    // Simulate delay
    await Future.delayed(Duration(milliseconds: 100));
    return _isLoggedIn;
  }

  static Future<void> login(String identifier) async {
    _isLoggedIn = true;
    if (identifier.contains("@")) {
      _userEmail = identifier;
    } else {
      _userPhone = identifier;
    }
    await Future.delayed(Duration(milliseconds: 100));
  }

  static Future<void> logout() async {
    _isLoggedIn = false;
    _userEmail = null;
    _userPhone = null;
  }

  static Future<bool> sendVerificationCode(String identifier) async {
    // MOCK: Fixed code 1234
    await Future.delayed(Duration(seconds: 2)); 
    return true;
  }

  static Future<bool> verifyCode(String code) async {
    await Future.delayed(Duration(seconds: 1));
    return code == "1234";
  }
}
