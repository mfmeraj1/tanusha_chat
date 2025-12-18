import 'package:shared_preferences/shared_preferences.dart';

class CipherService {
  // Updated Cipher: Fixed width 2 digits (01-26) to allow no spaces.
  // A=01, B=02, ... Z=26.

  static String encrypt(String plainText) {
    StringBuffer buffer = StringBuffer();
    String upper = plainText.toUpperCase();

    for (int i = 0; i < upper.length; i++) {
      int charCode = upper.codeUnitAt(i);
      // Check if it's a letter A-Z
      if (charCode >= 65 && charCode <= 90) {
        int val = charCode - 64;
        // Pad with zero if less than 10, e.g., 1 -> "01"
        buffer.write(val.toString().padLeft(2, '0'));
      } else {
        // For non-letters, we must decide. 
        // If we just append " " or "?" it breaks the "2 digit" stream.
        // Let's keep them as is? But then "01 02" might look like space.
        // Requirement: "each letter does not have any space".
        // Let's strip non-letters? Or keep them.
        buffer.write(upper[i]);
      }
    }
    return buffer.toString();
  }

  static String decrypt(String cipherText) {
    // Strategy: Read 2 chars at a time if they are digits.
    StringBuffer buffer = StringBuffer();
    
    int i = 0;
    while (i < cipherText.length) {
      // Check if next 2 chars are digits
      if (i + 1 < cipherText.length && 
          _isDigit(cipherText[i]) && 
          _isDigit(cipherText[i+1])) {
        
        String chunk = cipherText.substring(i, i + 2);
        int? val = int.tryParse(chunk);
        
        if (val != null && val >= 1 && val <= 26) {
          buffer.write(String.fromCharCode(val + 64));
          i += 2;
        } else {
          // If 99 or something out of range, just print it?
          // Or maybe it's just numbers in text.
          buffer.write(cipherText[i]);
          i++;
        }
      } else {
        buffer.write(cipherText[i]);
        i++;
      }
    }
    return buffer.toString();
  }

  static bool _isDigit(String char) {
    return RegExp(r'[0-9]').hasMatch(char);
  }

  static Future<bool> validatePin(String inputPin) async {
    final prefs = await SharedPreferences.getInstance();
    final String storedPin = prefs.getString('user_pin') ?? '1234';
    return inputPin == storedPin;
  }

  static Future<void> setPin(String newPin) async {
     final prefs = await SharedPreferences.getInstance();
     await prefs.setString('user_pin', newPin);
  }
}
