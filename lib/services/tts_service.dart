
class TtsService {
  // Mock service - Disabled to allow app to run without plugins
  // static FlutterTts _flutterTts = FlutterTts();

  static void init() async {
    print("TTS Service (Mock) Initialized");
  }

  static Future<void> speak(String text) async {
    print("TTS (Mock Speak): $text");
  }

  static Future<void> stop() async {
     print("TTS (Mock Stop)");
  }
   
  static Future<void> setPitch(double pitch) async {}
}
