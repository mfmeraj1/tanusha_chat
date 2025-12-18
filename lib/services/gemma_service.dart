import 'dart:async';
import 'dart:js_util' as js_util;
import 'package:flutter/foundation.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html; 

class GemmaService {
  static bool isSupported = kIsWeb;
  static bool isReady = false;
  static bool isLoading = false;
  
  // Stream for progress updates (e.g. "Loading 20%...")
  static final StreamController<String> _progressController = StreamController<String>.broadcast();
  static Stream<String> get onProgress => _progressController.stream;

  /// Sets up the listener for JS events. call this once.
  static void initializeListener() {
    if (!kIsWeb) return;
    
    // Listen to the custom event dispatch from JS
    html.window.on['gemma-progress'].listen((event) {
      if (event is html.CustomEvent) {
         _progressController.add(event.detail.toString());
      }
    });
  }

  /// Triggers the download and loading of Gemma 2B (1.3GB)
  static Future<String> loadModel() async {
    if (!kIsWeb) return "Not on Web";
    if (isReady) return "Already Ready";
    if (isLoading) return "Brain is loading... please wait."; // Prevent double loading
    
    isLoading = true;
    _progressController.add("Starting Download (1 mins)...");
    
    try {
      // Call window.loadGemmaCore()
      // We use js_util to interact with the raw JS window object
      var promise = js_util.callMethod(html.window, 'loadGemmaCore', []);
      var result = await js_util.promiseToFuture(promise);
      
      isReady = true;
      isLoading = false;
      return result.toString();
    } catch (e) {
      isLoading = false;
      return "Error loading Gemma: $e";
    }
  }

  /// Sends a prompt to the local brain
  static Future<String?> chat(String prompt) async {
    if (!isReady) return "Brain not loaded. Please go to Settings to download Gemma.";
    try {
      var promise = js_util.callMethod(html.window, 'askGemmaCore', [prompt]);
      var result = await js_util.promiseToFuture(promise);
      return result.toString();
    } catch (e) {
      return "Gemma Error: $e";
    }
  }
}
