import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tanusha_chat/services/cipher_service.dart';
import 'package:tanusha_chat/theme/app_theme.dart';
import 'package:tanusha_chat/services/ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tanusha_chat/services/gemma_service.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController(); // DeepSeek Key
  final TextEditingController _geminiKeyController = TextEditingController(); // Gemini Key
  final TextEditingController _openAiKeyController = TextEditingController(); // OpenAI Key

  // Training Mode UI
  String _trainingStatus = "Ready to Train";
  
  // Appearance UI
  String _selectedBackground = "assets/background.png";

  // Gemma UI
  bool _gemmaLoading = false;
  String _gemmaProgress = "Initializing...";

  @override
  void initState() {
    super.initState();
    _loadSettings();
    
    // Listen to background training updates
    AiService.onTrainingStatus.listen((status) {
      if (mounted) {
        setState(() {
           _trainingStatus = status;
        });
      }
    });

    // Listen to Gemma Download Progress
    GemmaService.onProgress.listen((progress) {
       if (mounted) {
          setState(() {
             _gemmaProgress = progress;
          });
       }
    });
  }

  void _loadGemma() async {
     setState(() {
        _gemmaLoading = true;
        _gemmaProgress = "Starting Download...";
     });
     
     String result = await GemmaService.loadModel();
     
     if (mounted) {
       setState(() {
          _gemmaLoading = false;
       });
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gemma Status: $result 🧠")));
     }
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _apiKeyController.text = prefs.getString('deepseek_api_key') ?? '';
      _geminiKeyController.text = prefs.getString('gemini_api_key') ?? ''; 
      _openAiKeyController.text = prefs.getString('openai_api_key') ?? '';
      
      _selectedBackground = prefs.getString('chat_background') ?? "assets/background.png";
    });
  }
  
  void _saveBackground(String val) async {
     setState(() {
       _selectedBackground = val;
     });
     final prefs = await SharedPreferences.getInstance();
     await prefs.setString('chat_background', val);
  }

  void _savePin() async {
    String newPin = _pinController.text;
    if (newPin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("PIN must be at least 4 digits")));
      return;
    }
    await CipherService.setPin(newPin);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("PIN Updated Successfully!")));
  }

  void _saveApiKey() async {
     final prefs = await SharedPreferences.getInstance();
     await prefs.setString('deepseek_api_key', _apiKeyController.text.trim());
     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("DeepSeek Brain Activated!")));
  }

  void _saveGeminiKey() async {
     final prefs = await SharedPreferences.getInstance();
     await prefs.setString('gemini_api_key', _geminiKeyController.text.trim());
     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Google Gemini Brain Activated! 🧠⚡")));
  }

  void _saveOpenAiKey() async {
     final prefs = await SharedPreferences.getInstance();
     await prefs.setString('openai_api_key', _openAiKeyController.text.trim());
     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("ChatGPT Model Activated! 🤖")));
  }

  void _toggleTraining() {
    if (AiService.isTraining) {
      AiService.stopTraining();
    } else {
      AiService.startBackgroundTraining();
    }
    setState(() {}); // Refresh button state
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tanusha Control Center 🧠")),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
             image: AssetImage('assets/background.png'),
             fit: BoxFit.cover,
             colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // --- 1. TRAINING CARD ---
              Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text("🧠 Neural Network Training", style: Theme.of(context).textTheme.headlineSmall),
                      SizedBox(height: 8),
                      Text("Train your AI offline with 1,000,000+ topics using DeepSeek.",
                        style: TextStyle(color: Colors.white70, fontSize: 12), textAlign: TextAlign.center),
                      
                      if (AiService.isTraining) ...[
                        SizedBox(height: 16),
                        CircularProgressIndicator(color: Colors.purpleAccent),
                        SizedBox(height: 8),
                        Text(_trainingStatus, style: TextStyle(color: Colors.purpleAccent), textAlign: TextAlign.center),
                        SizedBox(height: 8),
                         SizedBox(width: double.infinity, child: ElevatedButton(
                          onPressed: _toggleTraining,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          child: Text("🛑 STOP TRAINING")
                        )),
                      ] else ...[
                        SizedBox(height: 16),
                        SizedBox(width: double.infinity, child: ElevatedButton(
                          onPressed: _toggleTraining,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16)
                          ),
                          child: Text("⚡ START INFINITE TRAINING ⚡", style: TextStyle(fontWeight: FontWeight.bold))
                        )),
                      ]
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // --- 1.5 APPEARANCE CARD 🎨 ---
              Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                       Text("🎨 Appearance", style: Theme.of(context).textTheme.headlineSmall),
                       SizedBox(height: 16),
                       DropdownButtonFormField<String>(
                         value: _selectedBackground,
                         decoration: InputDecoration(
                           labelText: "Chat Background",
                           border: OutlineInputBorder(),
                           prefixIcon: Icon(Icons.wallpaper, color: Colors.cyanAccent),
                           filled: true,
                           fillColor: Colors.grey[900],
                         ),
                         dropdownColor: Colors.grey[900],
                         items: [
                           DropdownMenuItem(value: "assets/background.png", child: Text("Default (Space)", style: TextStyle(color: Colors.white))),
                           DropdownMenuItem(value: "black", child: Text("Midnight Black", style: TextStyle(color: Colors.white))),
                           DropdownMenuItem(value: "blue", child: Text("Deep Ocean", style: TextStyle(color: Colors.white))),
                           DropdownMenuItem(value: "purple", child: Text("Royal Purple", style: TextStyle(color: Colors.white))),
                         ],
                         onChanged: (val) {
                           if (val != null) _saveBackground(val);
                         },
                       ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // --- 2. SECURITY CARD ---
              Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text("Security", style: Theme.of(context).textTheme.headlineSmall),
                      SizedBox(height: 16),
                      TextField(
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "New PIN",
                          hintText: "Enter new numeric PIN",
                          prefixIcon: Icon(Icons.lock),
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _savePin, child: Text("Save PIN")))
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // --- 3. GOOGLE GEMINI CARD ⚡ ---
               Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text("⚡ Google Gemini (Fast & Free)", style: Theme.of(context).textTheme.headlineSmall),
                      SizedBox(height: 8),
                      Text(
                        "The smartest brain! Get a free key from Google AI Studio.",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      TextField(
                        controller: _geminiKeyController,
                        decoration: InputDecoration(
                          labelText: "Gemini API Key",
                          hintText: "AIza...",
                          prefixIcon: Icon(Icons.flash_on, color: Colors.amber),
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveGeminiKey, child: Text("Activate Gemini Brain 🧠"))),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // --- 3.5 OPENAI / CHATGPT CARD 🤖 ---
               Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text("🤖 OpenAI (ChatGPT)", style: Theme.of(context).textTheme.headlineSmall),
                      SizedBox(height: 8),
                      Text(
                        "Use your own OpenAI Key to power Tanusha with GPT-3.5 or GPT-4.",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      TextField(
                        controller: _openAiKeyController,
                        decoration: InputDecoration(
                          labelText: "OpenAI API Key",
                          hintText: "sk-...",
                          prefixIcon: Icon(Icons.smart_toy, color: Colors.green),
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveOpenAiKey, child: Text("Activate ChatGPT Brain 🤖"))),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // --- 4. LOCAL GEMMA CARD 🧠 ---
               Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                       Text("🧠 Local Brain (Gemma 2B)", style: Theme.of(context).textTheme.headlineSmall),
                       SizedBox(height: 8),
                       Text(
                         "Download Google's Gemma 2B model to run LOCALLY in your browser. (1.3GB Download - WiFi Recommended)",
                         style: TextStyle(color: Colors.white70, fontSize: 12),
                         textAlign: TextAlign.center,
                       ),
                       SizedBox(height: 16),
                       if (_gemmaLoading) ...[
                          CircularProgressIndicator(color: Colors.greenAccent),
                          SizedBox(height: 8),
                          Text(_gemmaProgress, style: TextStyle(color: Colors.greenAccent)),
                       ] else ...[
                          SizedBox(width: double.infinity, child: ElevatedButton.icon(
                            icon: Icon(Icons.download_for_offline),
                            label: Text(GemmaService.isReady ? "Re-Initialize Gemma" : "Download & Load Gemma"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _loadGemma,
                          )),
                       ]
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // --- 5. BACKUP CARD 💾 ---
              Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                       Text("Backup & Restore Brain 💾", style: Theme.of(context).textTheme.headlineSmall),
                       SizedBox(height: 16),
                       Row(
                         children: [
                           Expanded(
                             child: OutlinedButton.icon(
                               icon: Icon(Icons.download, color: AppTheme.accentColor),
                               label: Text("Backup", style: TextStyle(color: AppTheme.accentColor)),
                               style: OutlinedButton.styleFrom(side: BorderSide(color: AppTheme.accentColor)),
                               onPressed: () async {
                                 String data = await AiService.exportBrain();
                                 Clipboard.setData(ClipboardData(text: data));
                                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Brain Data Copied to Clipboard! 📋")));
                               },
                             ),
                           ),
                           SizedBox(width: 8),
                           Expanded(
                             child: OutlinedButton.icon(
                               icon: Icon(Icons.upload, color: Colors.greenAccent),
                               label: Text("Restore", style: TextStyle(color: Colors.greenAccent)),
                               style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.greenAccent)),
                               onPressed: () {
                                  TextEditingController _pasteController = TextEditingController();
                                  showDialog(context: context, builder: (ctx) => AlertDialog(
                                    backgroundColor: AppTheme.surface,
                                    title: Text("Paste Backup Data 📋", style: TextStyle(color: Colors.white)),
                                    content: TextField(
                                      controller: _pasteController,
                                      maxLines: 5,
                                      style: TextStyle(color: Colors.white70, fontSize: 10),
                                      decoration: InputDecoration(hintText: "Paste data here..."),
                                    ),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
                                      ElevatedButton(
                                        child: Text("Restore"),
                                        onPressed: () async {
                                           bool success = await AiService.importBrain(_pasteController.text);
                                           Navigator.pop(ctx);
                                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? "Restored! 🧠" : "Failed! ❌")));
                                        },
                                      )
                                    ],
                                  ));
                               },
                             ),
                           ),
                         ],
                       )
                    ],
                  ),
                ),
              ),

              // --- 6. API KEY CARD (DeepSeek - Legacy/Backup) ---
               Card(
                color: AppTheme.surface.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text("Old Brain (DeepSeek)", style: Theme.of(context).textTheme.headlineSmall),
                      SizedBox(height: 8),
                      Text("Legacy AI if you have credits.", style: TextStyle(color: Colors.white70, fontSize: 10)),
                      SizedBox(height: 16),
                      TextField(
                        controller: _apiKeyController,
                        decoration: InputDecoration(
                          labelText: "DeepSeek API Key",
                          hintText: "sk-...",
                          prefixIcon: Icon(Icons.psychology),
                        ),
                      ),
                      SizedBox(height: 16),
                      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveApiKey, child: Text("Save Legacy Key"))),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 32),

            ],
          ),
        ),
      ),
    );
  }
}
