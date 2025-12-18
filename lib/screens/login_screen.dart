import 'package:flutter/material.dart';
import 'package:tanusha_chat/screens/chat_screen.dart';
import 'package:tanusha_chat/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  
  bool _codeSent = false;
  bool _isLoading = false;
  String? _error;

  void _sendCode() async {
    String input = _inputController.text.trim();
    if (input.isEmpty || input.length < 5) {
      setState(() { _error = "Please enter a valid Email or Phone Number"; });
      return;
    }

    setState(() { _isLoading = true; _error = null; });
    
    // Call Auth Service
    bool success = await AuthService.sendVerificationCode(input);
    
    setState(() { 
      _isLoading = false; 
      if (success) {
        _codeSent = true; 
        _error = null;
      } else {
        _error = "Failed to send code. Try again.";
      }
    });

    if (success) {
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("Verification code sent! (Demo Code: 1234) 📩"))
       );
    }
  }

  void _verifyAndLogin() async {
     String code = _codeController.text.trim();
     setState(() { _isLoading = true; _error = null; });

     bool isValid = await AuthService.verifyCode(code);
     setState(() { _isLoading = false; });

     if (isValid) {
       // Login Success!
       await AuthService.login(_inputController.text);
       Navigator.of(context).pushReplacement(
         MaterialPageRoute(builder: (_) => ChatScreen())
       );
     } else {
       setState(() { _error = "Invalid Code! Please try 1234."; });
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Tanusha AI", style: TextStyle(color: Colors.pinkAccent, fontSize: 32, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("Sign in to continue 🔐", style: TextStyle(color: Colors.grey, fontSize: 16)),
              SizedBox(height: 40),

              if (!_codeSent) ...[
                // STEP 1: Email/Phone
                TextField(
                  controller: _inputController,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Mobile Number or Email",
                    labelStyle: TextStyle(color: Colors.grey),
                    prefixIcon: Icon(Icons.person, color: Colors.pinkAccent),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.pinkAccent)),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isLoading ? null : _sendCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    minimumSize: Size(double.infinity, 50)
                  ),
                  child: _isLoading 
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Send Verification Code"),
                ),
              ] else ...[
                // STEP 2: Verify Code
                Text("Enter the code sent to ${_inputController.text}", style: TextStyle(color: Colors.white70)),
                SizedBox(height: 20),
                TextField(
                  controller: _codeController,
                  style: TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 4),
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "----",
                    hintStyle: TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.pinkAccent)),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isLoading ? null : _verifyAndLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: Size(double.infinity, 50)
                  ),
                  child: _isLoading 
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Verify & Login"),
                ),
                TextButton(
                  onPressed: () { setState(() { _codeSent = false; }); },
                  child: Text("Change Number/Email", style: TextStyle(color: Colors.grey)),
                )
              ],

              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(_error!, style: TextStyle(color: Colors.redAccent)),
                )
            ],
          ),
        ),
      ),
    );
  }
}
