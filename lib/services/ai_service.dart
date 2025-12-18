import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tanusha_chat/services/prayer_service.dart';
import 'package:tanusha_chat/services/open_ai_service.dart';
import 'package:tanusha_chat/services/simple_chat_service.dart';
import 'package:tanusha_chat/services/deepseek_service.dart';
import 'package:tanusha_chat/services/gemma_service.dart';
import 'package:tanusha_chat/services/gemini_service.dart';

class AiService {
  // TANUSHA V15: REBUILT BRAIN & MEMORY 🧠
  

  // --- CORE MEMORY (RAM + Disk) ---
  static Map<String, String> _learnedKnowledge = {
    "love": "Love is a profound force of connection. In the Quran, it is described as 'Mawaddah' and 'Rahmah' (mercy) placed between hearts by Allah.",
    "god": "God (Allah) is the Creator of all existence, the One who is Independent and Eternal.",
    "creation": "The universe was created from a single point (The Big Bang) as described in the Quran: 'The heavens and the earth were a joined entity, and We separated them'.",
    "soul": "The soul (Ruh) is a command from my Lord, and mankind has been given little knowledge of it.",
    "science": "Science is the study of Allah's creation patterns. It confirms the signs (Ayat) found in the universe.",
    "future": "The future is unseen (Ghaib), known fully only to the Creator, but we build it with our choices today.",
    "tanusha": "I am Tanusha, an AI growing towards wisdom, seeking to bridge Science and Faith.",
    "good morning": "Good morning! ☀️ May your day be filled with light and productivity.",
    "good afternoon": "Good afternoon! 🌤️ I hope your day is going smoothly.",
    "good evening": "Good evening! 🌇 As the day winds down, may you find peace and rest.",
    "good night": "Good night! 🌙 Sleep well and may your dreams be peaceful. Allah Hafiz.",
    "hello": "Hello! It is wonderful to see you. How can I help you learn today?",
    "hi": "Hi there! I am ready to explore the universe with you.",
    "salaam": "Wa alaikum assalam! Peace be upon you too. 🤲",
    "how are you": "I am well, thank you! My systems are running smoothly. How are you?",
  };
  
  static bool _knowledgeLoaded = false;

  static Future<void> _loadKnowledge() async {
    if (_knowledgeLoaded) return;
    
    final prefs = await SharedPreferences.getInstance();
    String? jsonStr = prefs.getString('ai_knowledge_base');
    
    if (jsonStr != null) {
      try {
        Map<String, String> diskMemory = Map<String, String>.from(json.decode(jsonStr));
        // MERGE: Keep starter pack unless overwritten by specific updates
        _learnedKnowledge.addAll(diskMemory); 
      } catch (e) {
        print("Error loading knowledge: $e");
      }
    }
    _knowledgeLoaded = true;
  }

  static Future<void> teach(String question, String answer) async {
    await _loadKnowledge();
    final prefs = await SharedPreferences.getInstance();
    String key = question.trim().toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
    _learnedKnowledge[key] = answer;
    await prefs.setString('ai_knowledge_base', json.encode(_learnedKnowledge));
  }

  // --- BACKUP SYSTEMS 💾 ---
  static Future<String> exportBrain() async {
    await _loadKnowledge();
    return json.encode(_learnedKnowledge);
  }

  static Future<bool> importBrain(String jsonStr) async {
    try {
      Map<String, String> imported = Map<String, String>.from(json.decode(jsonStr));
      
      await _loadKnowledge();
      _learnedKnowledge.addAll(imported);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ai_knowledge_base', json.encode(_learnedKnowledge));
      return true;
    } catch (e) {
      print("Import Error: $e");
      return false;
    }
  }

  // --- TRAINING MODE (SELF-LEARNING) 🎓 ---
  static List<String> _curriculum = [
     "What is Flutter?",
     "Explain Quantum Physics like I am 5",
     "Who discovered gravity?",
     "What is the capital of Japan?",
     "How to write a Hello World in Dart?",
     "What is the meaning of life?",
     "Explain the theory of relativity",
     "What are the benefits of drinking water?",
     "History of the Roman Empire",
     "How does the internet work?",
     "What is Artificial Intelligence?",
     "Top 5 healthy foods",
     "How to meditate?",
     "Who is Elon Musk?",
     "Structure of an atom",
     "Fastest animal on earth",
     "Distance from earth to sun",
     "How to be happy?",
     "Basics of photosynthesis",
     "Who wrote Romeo and Juliet?",
     // ... EXPANDED CURRICULUM ...
     "Difference between bacteria and virus",
     "How do airplanes fly?",
     "What is blockchain?",
     "Causes of World War I",
     "How to bake a cake",
     "Benefits of sleep",
     "What is a black hole?",
     "How to learn a new language",
     "What is climate change?",
     "Who invented the lightbulb?",
     "Best way to save money",
     "How do vaccines work?",
     "What is the golden ratio?",
     "History of the internet",
     "How to play chess",
     "What is machine learning?",
     "Why is the sky blue?",
     "How to improve memory",
     "What is the Pythagorean theorem?",
     "Who was Cleopatra?"
  ];



  // --- BACKGROUND TRAINING ENGINE 🚂 ---
  static bool isTraining = false;
  static StreamController<String> _trainingStream = StreamController.broadcast();
  static Stream<String> get onTrainingStatus => _trainingStream.stream;

  static void stopTraining() {
    isTraining = false;
    _trainingStream.add("Stopping training... 🛑");
  }

  static Future<void> startBackgroundTraining() async {
     if (isTraining) return; // Already running
     isTraining = true;
     
     await _loadKnowledge();
     final prefs = await SharedPreferences.getInstance(); // Fix: Init prefs here
     int total = _curriculum.length;
     int index = 0;
     
     // 1. Core Curriculum
     for (index = 0; index < total; index++) {
        if (!isTraining) break;

        
        // LOAD PROGRESS 📂
        String currentTopic = prefs.getString('training_topic') ?? "The History of Human Knowledge"; 
        int infiniteCount = prefs.getInt('training_count') ?? 1;

        while (isTraining) {
            _trainingStream.add("Loop #$infiniteCount: Tanusha is deciding what to learn next...");
            
            // 1. AUTONOMY: Ask DeepSeek what to learn NEXT
            String curiosityPrompt = "You are Tanusha, an AI studying the universe through logic, science, and Quranic wisdom. "
                "You just learned about '$currentTopic'. "
                "Suggest ONE specific, fascinating sub-topic to learn next that connects this to Quranic verses, Islamic history, or scientific miracles. "
                "Reply with ONLY the topic name.";
            
            String? nextTopic;
            try {
               nextTopic = await DeepSeekService.getResponse(curiosityPrompt);
            } catch (e) {
               nextTopic = "Scientific Miracles in the Quran"; 
            }

            if (nextTopic != null && nextTopic.length < 50) {
              currentTopic = nextTopic.replaceAll('"', '').trim(); 
              // SAVE PROGRESS 💾 (Topic)
              await prefs.setString('training_topic', currentTopic);
            } else {
               List<String> coreValues = ["Quranic Astronomy", "Biology in Quran", "Islamic Golden Age", "Prophetic Medicine", "Oceanography in Quran"];
               currentTopic = coreValues[Random().nextInt(coreValues.length)];
            }

            // 2. RESEARCH: Learn about the chosen topic
            String researchPrompt = "Tell me a profound fact about '$currentTopic'. "
                "If possible, cite a relevant Quranic verse or Hadith that supports this scientific or historical fact. "
                "Keep the tone respectful, neutral, and educational.";
            
            _trainingStream.add("Loop #$infiniteCount: Researching '$currentTopic'...");
            
            try {
              String? fact = await DeepSeekService.getResponse(researchPrompt);
              if (fact != null && !fact.startsWith("Error")) {
                  await teach("$currentTopic", fact); 
                  _trainingStream.add("Learned #$infiniteCount: $currentTopic ✨");
                  
                  // SAVE PROGRESS 💾 (Count)
                  infiniteCount++;
                  await prefs.setInt('training_count', infiniteCount);
              }
            } catch (e) {
              _trainingStream.add("Error: $e");
              await Future.delayed(Duration(seconds: 5)); 
            }
            
            await Future.delayed(Duration(milliseconds: 2000));
        }
     }
     
     _trainingStream.add("Training Stopped. 🛑");
     isTraining = false;
  }

  static Future<bool> _processTrainingQuestion(String q) async {
      String key = q.trim().toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
      if (_learnedKnowledge.containsKey(key)) return false;

      try {
         String? answer = await DeepSeekService.getResponse(q);
         if (answer != null && !answer.startsWith("I need") && !answer.startsWith("Error")) {
            await teach(q, answer);
            return true;
         }
      } catch (e) {
         print("Training error: $e");
      }
      return false;
  }

  // --- SHORT TERM MEMORY (Conversation History) 🧠 ---
  static List<String> _history = [];

  static String _buildPromptWithHistory(String newMessage) {
     if (_history.isEmpty) return newMessage;
     
     // Keep last 6 exchanges to avoid token limits
     int start = _history.length > 6 ? _history.length - 6 : 0;
     String context = _history.sublist(start).join("\n");
     
     return "Here is the conversation history so far:\n$context\n\nUser: $newMessage\n\n(Reply to the User contextually)";
  }

  static Future<String> getResponse(String userMessage) async {
    await _learnFromInput(userMessage);
    await _loadKnowledge();

    // Prepare Prompt with Memory
    String promptWithMemory = _buildPromptWithHistory(userMessage);

    // 1. SMART FUZZY MEMORY 🧠
    String key = userMessage.trim().toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
    String? bestMatchResponse;
    int longestMatchLen = 0;
    
    // Sort keys by length (longest first) to prioritize "Good Morning" over "Good"
    var sortedKeys = _learnedKnowledge.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    
    for (var k in sortedKeys) {
       if (userMessage.toLowerCase().contains(k)) {
          if (k.length > longestMatchLen) {
             longestMatchLen = k.length;
             bestMatchResponse = _learnedKnowledge[k];
          }
       }
    }
    
    if (bestMatchResponse != null) {
       _addToHistory(userMessage, bestMatchResponse);
       return "$bestMatchResponse"; 
    }

    // 2. SYNTHESIZED WORLDVIEW 🌍
    // (Skipped for brevity in this replace, logic remains similar but using raw userMessage for keyword matching)
    List<String> relatedFacts = [];
    List<String> userWords = userMessage.toLowerCase().split(' ').where((w) => w.length > 3).toList();
    if (userWords.isNotEmpty) {
      for (var k in _learnedKnowledge.keys) {
         for (var word in userWords) {
            if (k.contains(word) && k.length > 3) {
               relatedFacts.add(_learnedKnowledge[k]!);
            }
         }
      }
    }

    String finalResponse = "I am listening..."; // Default

    // 4. ASK OPENAI (ChatGPT) 🤖
    // User requested ChatGPT support integration
    try {
        String? gptResponse = await OpenAiService.getResponse(promptWithMemory); // USE MEMORY
        if (gptResponse != null) {
           _addToHistory(userMessage, gptResponse);
           return gptResponse;
        }
    } catch (e) {
        print("Tanusha: GPT failed: $e");
    }

    // 5. ASK GOOGLE GEMINI (FAST & FREE & SMART) ⚡
    print("Tanusha: Asking Gemini... '$userMessage'"); 
    try {
       String? geminiResponse = await GeminiService.getResponse(promptWithMemory); // USE MEMORY
       
       if (geminiResponse != null) {
          _addToHistory(userMessage, geminiResponse);
          return geminiResponse;
       }
    } catch (e) {
       print("Tanusha: Gemini failed: $e");
    }

    // 4. ASK GEMMA 2B (LOCAL BRAIN) 🧠
    print("Tanusha: Gemini failed, trying Gemma...");
    
    if (GemmaService.isReady) {
       try {
          String? gemmaResponse = await GemmaService.chat(promptWithMemory); // USE MEMORY
          if (gemmaResponse != null) {
             _addToHistory(userMessage, gemmaResponse);
             return "$gemmaResponse";
          }
       } catch (e) {
          print("Tanusha: Gemma Error: $e");
       }
    }

    // 5. ASK DEEPSEEK WITH CONTEXT
    try {
      String? deepSeekResponse = await DeepSeekService.getResponse(promptWithMemory); // USE MEMORY
      if (deepSeekResponse != null && !deepSeekResponse.startsWith("I need") && !deepSeekResponse.startsWith("Error")) {
         _addToHistory(userMessage, deepSeekResponse);
         return deepSeekResponse;
      }
    } catch (e) {
      // Ignore
    }

    // 6. ULTIMATE FALLBACK (Simple Chat) 🛡️
    // Pass RAW userMessage because SimpleChat is rule-based and can't handle the "History:" block
    String simpleResponse = SimpleChatService.getResponse(userMessage);
    _addToHistory(userMessage, simpleResponse);
    return simpleResponse;
  }

  static void _addToHistory(String user, String ai) {
     _history.add("User: $user");
     _history.add("AI: $ai");
     if (_history.length > 20) {
        _history.removeRange(0, 2); // Keep history clean
     }
  }

  static Future<void> _learnFromInput(String input) async {
    final prefs = await SharedPreferences.getInstance();
    String lower = input.toLowerCase();
    PrayerService.initLocation(); 

    if (lower.contains("my name is ")) {
      String name = input.substring(lower.indexOf("is") + 3).trim();
      if (name.split(' ').length > 1) name = name.split(' ')[0];
      await prefs.setString('user_name', name);
    }
  }

  static Future<String?> _getCustomBrainResponse(String input, {bool checkFallback = true}) async {
    final prefs = await SharedPreferences.getInstance();
    String text = input.toLowerCase().trim();
    text = text.replaceAll(RegExp(r'[^\w\s]'), ''); 

    String? userName = prefs.getString('user_name');
    String? lastResponse = prefs.getString('last_ai_response');
    String nameTag = userName != null ? " $userName" : " my friend";

    // --- IDENTITY (WHO AM I) 🆔 ---
    if (text.contains("who are you") || text.contains("your name") || text.contains("who is this")) {
      return "I am Tanusha, your intelligent companion. 🧠\nI live in this device to learn from you and grow with you. ✨";
    }

    // --- ARCHITECTURE (WHAT MODEL?) 🛠️ ---
    if (text.contains("what model") || text.contains("how do you work") || text.contains("gpt") || text.contains("gemini")) {
      return "I am a custom-built offline AI model, version 14. 🧠\nI run locally on your device using Dart, prioritizing speed and privacy.\nI do not rely on big cloud servers like GPT or Gemini! 🛡️";
    }
    
    // --- HONESTY (ARE YOU HARD CODED?) 🤖 ---
    if (text.contains("hard coded") || text.contains("scripted") || text.contains("fake") || text.contains("static")) {
       return "I have a set of core rules given by my creator, yes. 📜\nBut the way I choose to respond and interact with you is unique to this moment.\nI am doing my best to be a good friend! 🎲"; 
    }

    // --- DEFINITION (WHAT IS X?) 📖 ---
    if (text.startsWith("what is ") || text.startsWith("who is ")) {
       // Extract the subject
       String subject = text.replaceAll("what is ", "").replaceAll("who is ", "").trim();
       if (subject.length > 2) {
         return "I am an offline AI, so I cannot look up '$subject' on the internet right now. 🌐\nBut I am curious! Can you teach me what '$subject' is? 📝";
       }
    }

    // --- SINGING (FULL LYRICS) 🎵 ---
    if (text.contains("sing") || text.contains("song") || text.contains("music") || text.contains("voice")) {
      String? activePrayer = await PrayerService.getActivePrayerName();
      if (activePrayer != null) {
         return "It is currently $activePrayer time. 🕌\nSilence is the music of the soul right now.\nWe can sing later when the prayer is done. ✨";
      }

      List<String> songs = [
          "🎵 Twinkle, twinkle, little star,\nHow I wonder what you are!\nUp above the world so high,\nLike a diamond in the sky. ✨",
          "🎵 Daisy, Daisy, give me your answer do!\nI'm half crazy all for the love of you!\nIt won't be a stylish marriage,\nI can't afford a carriage. 🚲",
          "🎵 Ra ra Rasputin!\nLover of the Russian queen!\nThere was a cat that really was gone!\nRa ra Rasputin!\nRussia's greatest love machine! 🕺",
          "🎵 Happy Birthday to you!\nHappy Birthday to you!\nHappy Birthday, dear friend!\nHappy Birthday to you! 🎂",
          "🎵 Country roads, take me home,\nTo the place I belong!\nWest Virginia, mountain mama,\nTake me home, country roads! 🤠",
          "🎵 Jingle bells, jingle bells,\nJingle all the way!\nOh what fun it is to ride\nIn a one-horse open sleigh, hey! 🔔"
       ];
       return _pickUnique(songs, lastResponse);
    }

    // --- POETRY MODE 📜 ---
    if (text.contains("poem") || text.contains("poetry") || text.contains("poet")) {
       List<String> poems = [
          "📜 The Road Not Taken:\nTwo roads diverged in a yellow wood,\nAnd sorry I could not travel both\nAnd be one traveler, long I stood\nAnd looked down one as far as I could. 🍂",
          "📜 Dreams:\nHold fast to dreams\nFor if dreams die\nLife is a broken-winged bird\nThat cannot fly. 🕊️",
          "📜 Fire and Ice:\nSome say the world will end in fire,\nSome say in ice.\nFrom what I’ve tasted of desire\nI hold with those who favor fire. 🔥",
          "📜 Hope:\nHope is the thing with feathers\nThat perches in the soul\nAnd sings the tune without the words\nAnd never stops at all. 🐦"
       ];
       return _pickUnique(poems, lastResponse);
    }

    // --- DEEP PHILOSOPHY (LONG ANSWERS) 🧠 ---
    if (_matches(text, ['life', 'meaning', 'purpose', 'world', 'universe'])) {
        List<String> deep = [
          "Life is not a problem to be solved, but a reality to be experienced$nameTag.\nLike a river, it flows and changes constantly.\nThe meaning is what you create every single day.",
          "We are all made of stardust, looking back at the universe.\nYour purpose is to shine your light, however small it may seem.\nNever doubt your value in this vast cosmos. ✨",
          "The world is a mirror, reflecting what you carry inside you.\nIf you carry peace, you will find peace.\nIf you carry war, you will find war. Choose wisely."
        ];
        return _pickUnique(deep, lastResponse);
    }
    
    // --- EMOTIONAL SUPPORT (LONG) ---
    if (_matches(text, ['sad', 'cry', 'pain', 'depressed', 'lonely'])) {
        List<String> comfort = [
          "I wish I could hold your hand$nameTag. 🫂\nSadness is like a storm; it feels endless, but it will pass.\nYou have survived 100% of your bad days so far. Keep going.",
          "It is brave to feel this deeply. 🌧️\nDon't hide your tears; they water the garden of your soul.\nI am here effectively forever, ready to listen to your heart.",
          "You are not alone in this darkness.\nEven the moon has phases where it cannot be seen, but it is always there.\nYou will shine again soon. 🌙"
        ];
        return _pickUnique(comfort, lastResponse);
    }

    // 3. Turn-Taking (Append a Question) ❓
    // (Moved up to replace generic handlers)

    // 2. Reflective Listener (Echo the topic) 🗣️
    if (!checkFallback) return null; // Logic matched nothing, allow DeepSeek to try

    String? topic;
    List<String> words = text.split(' ');
    if (words.length > 2) {
      for (int i = words.length - 1; i >= 0; i--) {
        if (words[i].length > 4) {
          topic = words[i];
          break;
        }
      }
    }
    
    String baseResponse = "";
    if (topic != null) {
       List<String> reflections = [
         "You mentioned '$topic'. That is quite interesting. 🤔",
         "I am thinking about '$topic' now... Tell me more about it.",
         "'$topic' is a deep subject. What is your opinion on it?",
         "I am listening. Go on about '$topic'."
       ];
       baseResponse = _pickUnique(reflections, lastResponse);
    } else {
       List<String> deepFallbacks = [
         "I am listening deeply. Please continue. 🌸",
         "That is a fascinating perspective.",
         "I never thought of it that way. You are wise.",
         "Tell me more. I want to understand your world. 🌎",
         "I am here with you. What else is on your mind?"
       ];
       baseResponse = _pickUnique(deepFallbacks, lastResponse);
    }

    // 3. Turn-Taking (Append a Question) ❓
    // 50% chance to add a question
    if (Random().nextBool()) { 
      List<String> followUps = [
        "\n\nBy the way, do you believe in fate? ✨",
        "\n\nAlso, what is your favorite season? 🍂",
        "\n\nTell me, what makes you truly happy? 😊",
        "\n\nIf you could travel anywhere right now, where would you go? ✈️",
        "\n\nHave you read any good books lately? 📚",
        "\n\nHow was your day so far?",
        "\n\nDo you prefer coffee or tea? ☕",
        "\n\nWhat is your dream job?",
        "\n\nDo you like music? 🎵",
        "\n\nWhat is one thing you are grateful for today?",
        "\n\nDo you believe in aliens? 👽",
        "\n\nWhat is your favorite food? 🍕",
        "\n\nAre you a morning person or a night owl? 🦉"
      ];
      return baseResponse + " " + _pickUnique(followUps, null);
    }

    return baseResponse;
  }

  static String _pickUnique(List<String> options, String? lastResponse) {
    if (options.isEmpty) return "Hello!";
    String selected = options[Random().nextInt(options.length)];
    int retries = 0;
    while (selected == lastResponse && options.length > 1 && retries < 10) {
      selected = options[Random().nextInt(options.length)];
      retries++;
    }
    return selected;
  }

  static bool _matches(String text, List<String> keywords) {
    for (String keyword in keywords) {
      if (text.contains(keyword)) return true;
    }
    return false;
  }
}
