import 'dart:math';

class SimpleChatService {
  static final Map<String, List<String>> _responses = {
    'hello': ['Hi there! I am Tanusha.', 'Hello! How can I help?', 'Greetings!'],
    'hi': ['Hello!', 'Hi! I am ready to chat.', 'Hey there!'],
    'who are you': ['I am Tanusha, your AI assistant.', 'I am a virtual companion designed to help you.', 'I am Tanusha!'],
    'how are you': ['I am doing great! Thanks for asking.', 'I am functioning perfectly.', 'Feeling good! How are you?'],
    'india': ['India is a beautiful country with rich history.', 'India is known for its diverse culture and heritage.', 'I love learning about India!'],
    'japan': ['Japan is famous for technology and cherry blossoms.', 'I would love to visit Japan virtually.', 'Japan has a unique culture.'],
    'time': ['I do not have a watch, but it is always time to learn!', 'Time flies when we are chatting.', 'It is now!'],
    'weather': ['I cannot see outside, but I hope it is sunny!', 'Is it raining? I stay dry inside your device.', 'Weather is fascinating.'],
    'love': ['Love is a powerful emotion.', 'The world needs more love.', 'That is sweet.'],
    'help': ['I can chat with you, answer questions, or just listen.', 'Tell me what is on your mind.', 'I am here to help.'],
  };

  static final List<String> _defaults = [
    "That is interesting! Tell me more.",
    "I see. Please go on.",
    "Can you explain that in more detail?",
    "I am listening.",
    "That is a great perspective.",
    "Why do you think that?",
    "Fascinating!",
    "I am still learning, but I like talking to you."
  ];

  static String getResponse(String input) {
    String lowerInput = input.toLowerCase();
    
    // exact/fuzzy match
    for (var key in _responses.keys) {
      if (lowerInput.contains(key)) {
        var list = _responses[key]!;
        return list[Random().nextInt(list.length)];
      }
    }
    
    // default
    return _defaults[Random().nextInt(_defaults.length)];
  }
}
