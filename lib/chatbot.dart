import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vedic Astrologer AI',
      theme: _buildTheme(),
      home: const ChatScreen(),
      debugShowCheckedModeBanner: false,
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      fontFamily: 'Georgia',
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFC87820),
        secondary: Color(0xFFF5C842),
        surface: Color(0xFFFAFAFA),
        background: Color(0xFFF8FAFC),
        onPrimary: Colors.white,
        onSurface: Color(0xFF1A0800),
      ),
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Color(0xFF1A0800),
        foregroundColor: Color(0xFFF5C842),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final List<ChatMessage> _messages = [];

  bool _isTyping = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _userName;
  String? _birthStar;
  String? _birthStarMalayalam;
  String? _birthTime;
  String? _birthPlace;
  DateTime? _birthDate;

  late AnimationController _typingAnimationController;
  late AnimationController _sendButtonController;
  late AnimationController _appBarController;

  // Complete Nakshatra mapping with Malayalam names
  final Map<String, Map<String, String>> _nakshatras = {
    'ashwini': {
      'malayalam': 'അശ്വതി (Aswathi)',
      'sanskrit': 'अश्विनी',
      'ruling_planet': 'Ketu (केतु)',
      'meaning': 'Horse tamer',
      'qualities': 'Swift, healing, adventurous',
      'remedy': 'Worship horses or feed horses, chant "Om Ketave Namah"'
    },
    'bharani': {
      'malayalam': 'ഭരണി (Bharani)',
      'sanskrit': 'भरणी',
      'ruling_planet': 'Venus (शुक्र)',
      'meaning': 'Bearer',
      'qualities': 'Responsible, creative, determined',
      'remedy': 'Offer white flowers to Goddess Durga'
    },
    'krittika': {
      'malayalam': 'കാർത്തിക (Karthika)',
      'sanskrit': 'कृत्तिका',
      'ruling_planet': 'Sun (सूर्य)',
      'meaning': 'Cutter',
      'qualities': 'Sharp, courageous, leader',
      'remedy': 'Offer water to Sun at sunrise'
    },
    'rohini': {
      'malayalam': 'രോഹിണി (Rohini)',
      'sanskrit': 'रोहिणी',
      'ruling_planet': 'Moon (चंद्र)',
      'meaning': 'Red one',
      'qualities': 'Creative, fertile, artistic',
      'remedy': 'Offer milk on Monday nights'
    },
    'mrigashira': {
      'malayalam': 'മകയിരം (Makayiram)',
      'sanskrit': 'मृगशिरा',
      'ruling_planet': 'Mars (मंगल)',
      'meaning': 'Deer head',
      'qualities': 'Curious, seeking, gentle',
      'remedy': 'Wear red coral, chant "Om Mangalaya Namah"'
    },
    'ardra': {
      'malayalam': 'തിരുവാതിര (Thiruvathira)',
      'sanskrit': 'आर्द्रा',
      'ruling_planet': 'Rahu (राहु)',
      'meaning': 'Moist',
      'qualities': 'Intense, transformative, emotional',
      'remedy': 'Chant Mahamrityunjaya mantra'
    },
    'punarvasu': {
      'malayalam': 'പുണർതം (Punartham)',
      'sanskrit': 'पुनर्वसु',
      'ruling_planet': 'Jupiter (बृहस्पति)',
      'meaning': 'Return of light',
      'qualities': 'Nurturing, abundant, wise',
      'remedy': 'Feed yellow fruits to Brahmins'
    },
    'pushya': {
      'malayalam': 'പൂയം (Pooyam)',
      'sanskrit': 'पुष्य',
      'ruling_planet': 'Saturn (शनि)',
      'meaning': 'Nourisher',
      'qualities': 'Sacred, prosperous, caring',
      'remedy': 'Worship Lord Shiva with milk'
    },
    'ashlesha': {
      'malayalam': 'ആയില്യം (Ayilyam)',
      'sanskrit': 'आश्लेषा',
      'ruling_planet': 'Mercury (बुध)',
      'meaning': 'Embrace',
      'qualities': 'Mystical, intuitive, powerful',
      'remedy': 'Chant Vishnu Sahasranamam'
    },
    'magha': {
      'malayalam': 'മകം (Makam)',
      'sanskrit': 'मघा',
      'ruling_planet': 'Ketu (केतु)',
      'meaning': 'Magnificent',
      'qualities': 'Royal, proud, respected',
      'remedy': 'Offer sesame seeds to ancestors'
    },
    'purvaphalguni': {
      'malayalam': 'പൂരം (Pooram)',
      'sanskrit': 'पूर्व फाल्गुनी',
      'ruling_planet': 'Venus (शुक्र)',
      'meaning': 'Former reddish',
      'qualities': 'Creative, romantic, joyful',
      'remedy': 'Offer white sandalwood'
    },
    'uttaraphalguni': {
      'malayalam': 'ഉത്രം (Uthram)',
      'sanskrit': 'उत्तर फाल्गुनी',
      'ruling_planet': 'Sun (सूर्य)',
      'meaning': 'Latter reddish',
      'qualities': 'Generous, helpful, balanced',
      'remedy': 'Donate wheat on Sunday'
    },
    'hasta': {
      'malayalam': 'അത്തം (Atham)',
      'sanskrit': 'हस्त',
      'ruling_planet': 'Moon (चंद्र)',
      'meaning': 'Hand',
      'qualities': 'Skillful, dexterous, clever',
      'remedy': 'Offer rice pudding to Moon'
    },
    'chitra': {
      'malayalam': 'ചിത്തിര (Chithira)',
      'sanskrit': 'चित्रा',
      'ruling_planet': 'Mars (मंगल)',
      'meaning': 'Brilliant',
      'qualities': 'Artistic, beautiful, creative',
      'remedy': 'Wear red clothes on Tuesday'
    },
    'swati': {
      'malayalam': 'ചോതി (Chothi)',
      'sanskrit': 'स्वाति',
      'ruling_planet': 'Rahu (राहु)',
      'meaning': 'Sword',
      'qualities': 'Independent, adaptable, free',
      'remedy': 'Chant Rahu mantras'
    },
    'vishakha': {
      'malayalam': 'വിശാഖം (Visakam)',
      'sanskrit': 'विशाखा',
      'ruling_planet': 'Jupiter (बृहस्पति)',
      'meaning': 'Forked',
      'qualities': 'Determined, focused, ambitious',
      'remedy': 'Offer yellow flowers to Lord Vishnu'
    },
    'anuradha': {
      'malayalam': 'അനിഴം (Anizham)',
      'sanskrit': 'अनुराधा',
      'ruling_planet': 'Saturn (शनि)',
      'meaning': 'Following Radha',
      'qualities': 'Loyal, friendly, balanced',
      'remedy': 'Feed crows on Saturday'
    },
    'jyestha': {
      'malayalam': 'തൃക്കേട്ട (Thrikketta)',
      'sanskrit': 'ज्येष्ठा',
      'ruling_planet': 'Mercury (बुध)',
      'meaning': 'Eldest',
      'qualities': 'Senior, powerful, protective',
      'remedy': 'Chant Budha mantra on Wednesday'
    },
    'mula': {
      'malayalam': 'മൂലം (Moolam)',
      'sanskrit': 'मूल',
      'ruling_planet': 'Ketu (केतु)',
      'meaning': 'Root',
      'qualities': 'Rooted, investigative, deep',
      'remedy': 'Worship Lord Ganesha'
    },
    'purvashada': {
      'malayalam': 'പൂരാടം (Pooradam)',
      'sanskrit': 'पूर्वाषाढ़ा',
      'ruling_planet': 'Venus (शुक्र)',
      'meaning': 'Former invincible',
      'qualities': 'Invincible, victorious, confident',
      'remedy': 'Offer white sweets'
    },
    'uttarashada': {
      'malayalam': 'ഉത്രാടം (Uthradam)',
      'sanskrit': 'उत्तराषाढ़ा',
      'ruling_planet': 'Sun (सूर्य)',
      'meaning': 'Latter invincible',
      'qualities': 'Grateful, victorious, noble',
      'remedy': 'Donate gold or orange flowers'
    },
    'shravana': {
      'malayalam': 'തിരുവോണം (Thiruvonam)',
      'sanskrit': 'श्रवण',
      'ruling_planet': 'Moon (चंद्र)',
      'meaning': 'Hearing',
      'qualities': 'Learned, listening, wise',
      'remedy': 'Offer white cloth to temples'
    },
    'dhanishta': {
      'malayalam': 'അവിട്ടം (Avittam)',
      'sanskrit': 'धनिष्ठा',
      'ruling_planet': 'Mars (मंगल)',
      'meaning': 'Wealthiest',
      'qualities': 'Musical, wealthy, famous',
      'remedy': 'Feed goats and sheep'
    },
    'shatabhisha': {
      'malayalam': 'ചതയം (Chathayam)',
      'sanskrit': 'शतभिषा',
      'ruling_planet': 'Rahu (राहु)',
      'meaning': 'Hundred physicians',
      'qualities': 'Healing, mysterious, scientific',
      'remedy': 'Chant healing mantras'
    },
    'purvabhadra': {
      'malayalam': 'പൂരട്ടാതി (Poorattathi)',
      'sanskrit': 'पूर्वभाद्रपद',
      'ruling_planet': 'Jupiter (बृहस्पति)',
      'meaning': 'Former lucky feet',
      'qualities': 'Spiritual, philosophical, wise',
      'remedy': 'Offer yellow fruits to Guru'
    },
    'uttarabhadra': {
      'malayalam': 'ഉത്രട്ടാതി (Uthrattathi)',
      'sanskrit': 'उत्तरभाद्रपद',
      'ruling_planet': 'Saturn (शनि)',
      'meaning': 'Latter lucky feet',
      'qualities': 'Patient, forgiving, calm',
      'remedy': 'Worship Lord Hanuman'
    },
    'revati': {
      'malayalam': 'രേവതി (Revathi)',
      'sanskrit': 'रेवती',
      'ruling_planet': 'Mercury (बुध)',
      'meaning': 'Prosperous',
      'qualities': 'Nurturing, protective, caring',
      'remedy': 'Feed fish and protect water bodies'
    },
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeGemini();
    _addWelcomeMessage();
  }

  void _initializeAnimations() {
    _typingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _sendButtonController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _appBarController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..forward();
  }

  Future<void> _initializeGemini() async {
    try {
      const apiKey = 'AIzaSyCX9zECZMJX3xKNl-icIXEkqcQ6dv17CJQ';
      Gemini.init(apiKey: apiKey, enableDebugging: false);
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Gemini initialization error: $e');
      setState(() {
        _isInitialized = false;
      });
    }
  }

  void _addWelcomeMessage() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            text: "🌟 നമസ്കാരം! I am your Vedic Astrologer AI. 🌟\n\n"
                "I specialize in 27 Nakshatras (Birth Stars):\n\n"
                "✨ Malayalam Nakshatra Names:\n"
                "1. അശ്വതി (Aswathi) 2. ഭരണി (Bharani) 3. കാർത്തിക (Karthika)\n"
                "4. രോഹിണി (Rohini) 5. മകയിരം (Makayiram) 6. തിരുവാതിര (Thiruvathira)\n"
                "7. പുണർതം (Punartham) 8. പൂയം (Pooyam) 9. ആയില്യം (Ayilyam)\n"
                "10. മകം (Makam) 11. പൂരം (Pooram) 12. ഉത്രം (Uthram)\n"
                "13. അത്തം (Atham) 14. ചിത്തിര (Chithira) 15. ചോതി (Chothi)\n"
                "16. വിശാഖം (Visakam) 17. അനിഴം (Anizham) 18. തൃക്കേട്ട (Thrikketta)\n"
                "19. മൂലം (Moolam) 20. പൂരാടം (Pooradam) 21. ഉത്രാടം (Uthradam)\n"
                "22. തിരുവോണം (Thiruvonam) 23. അവിട്ടം (Avittam) 24. ചതയം (Chathayam)\n"
                "25. പൂരട്ടാതി (Poorattathi) 26. ഉത്രട്ടാതി (Uthrattathi) 27. രേവതി (Revathi)\n\n"
                "Please share your birth details:\n"
                "📛 Your name\n"
                "✨ Birth star (Nakshatram) - e.g., 'Rohini' or 'രോഹിണി'\n"
                "📅 Date of birth\n"
                "⏰ Time of birth\n"
                "📍 Place of birth\n\n"
                "I will analyze your Graha Nila and provide personalized guidance! 🔮",
            isUser: false,
            timestamp: DateTime.now(),
          ));
        });
      }
    });
  }

  @override
  void dispose() {
    _typingAnimationController.dispose();
    _sendButtonController.dispose();
    _appBarController.dispose();
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final userMessage = _textController.text.trim();
    if (userMessage.isEmpty || _isLoading || !_isInitialized) return;

    HapticFeedback.lightImpact();

    // Extract birth details
    _extractBirthDetails(userMessage);

    setState(() {
      _messages.add(ChatMessage(
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _textController.clear();
      _isLoading = true;
      _isTyping = true;
    });

    _sendButtonController.forward().then((_) => _sendButtonController.reverse());
    await _scrollToBottom();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final astrologicalPrompt = _buildAstrologicalPrompt(userMessage);

      final response = await Gemini.instance.prompt(
        parts: [Part.text(astrologicalPrompt)],
      );

      if (mounted) {
        final botReply = response?.output ??
            _getFallbackResponse(userMessage);

        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: botReply,
            isUser: false,
            timestamp: DateTime.now(),
          ));
          _isLoading = false;
        });

        await _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: _getFallbackResponse(userMessage),
            isUser: false,
            timestamp: DateTime.now(),
            isError: false,
          ));
          _isLoading = false;
        });

        await _scrollToBottom();
      }
    }
  }

  String _getNakshatraDetails(String starName) {
    starName = starName.toLowerCase();

    // Map Malayalam names to keys
    final malayalamToKey = {
      'അശ്വതി': 'ashwini', 'aswathi': 'ashwini',
      'ഭരണി': 'bharani', 'bharani': 'bharani',
      'കാർത്തിക': 'krittika', 'karthika': 'krittika',
      'രോഹിണി': 'rohini', 'rohini': 'rohini',
      'മകയിരം': 'mrigashira', 'makayiram': 'mrigashira',
      'തിരുവാതിര': 'ardra', 'thiruvathira': 'ardra',
      'പുണർതം': 'punarvasu', 'punartham': 'punarvasu',
      'പൂയം': 'pushya', 'pooyam': 'pushya',
      'ആയില്യം': 'ashlesha', 'ayilyam': 'ashlesha',
      'മകം': 'magha', 'makam': 'magha',
      'പൂരം': 'purvaphalguni', 'pooram': 'purvaphalguni',
      'ഉത്രം': 'uttaraphalguni', 'uthram': 'uttaraphalguni',
      'അത്തം': 'hasta', 'atham': 'hasta',
      'ചിത്തിര': 'chitra', 'chithira': 'chitra',
      'ചോതി': 'swati', 'chothi': 'swati',
      'വിശാഖം': 'vishakha', 'visakam': 'vishakha',
      'അനിഴം': 'anuradha', 'anizham': 'anuradha',
      'തൃക്കേട്ട': 'jyestha', 'thrikketta': 'jyestha',
      'മൂലം': 'mula', 'moolam': 'mula',
      'പൂരാടം': 'purvashada', 'pooradam': 'purvashada',
      'ഉത്രാടം': 'uttarashada', 'uthradam': 'uttarashada',
      'തിരുവോണം': 'shravana', 'thiruvonam': 'shravana',
      'അവിട്ടം': 'dhanishta', 'avittam': 'dhanishta',
      'ചതയം': 'shatabhisha', 'chathayam': 'shatabhisha',
      'പൂരട്ടാതി': 'purvabhadra', 'poorattathi': 'purvabhadra',
      'ഉത്രട്ടാതി': 'uttarabhadra', 'uthrattathi': 'uttarabhadra',
      'രേവതി': 'revati', 'revathi': 'revati',
    };

    String? key = malayalamToKey[starName];
    if (key == null) {
      // Try direct English name match
      for (var entry in _nakshatras.entries) {
        if (entry.key.contains(starName)) {
          key = entry.key;
          break;
        }
      }
    }

    if (key != null && _nakshatras.containsKey(key)) {
      final data = _nakshatras[key]!;
      return """
✨ **Nakshatra Analysis** ✨

📛 **Malayalam:** ${data['malayalam']}
🕉️ **Sanskrit:** ${data['sanskrit']}
🌍 **Ruling Planet:** ${data['ruling_planet']}
💫 **Meaning:** ${data['meaning']}
🌟 **Qualities:** ${data['qualities']}
🙏 **Remedy:** ${data['remedy']}

This star brings unique blessings. For detailed Graha Nila analysis, please share your complete birth time and place! 🔮
""";
    }

    return "";
  }

  String _buildAstrologicalPrompt(String userMessage) {
    String context = "";
    String nakshatraInfo = "";

    if (_userName != null || _birthStar != null || _birthTime != null) {
      context = "User details: ";
      if (_userName != null) context += "Name: $_userName. ";
      if (_birthStar != null) {
        context += "Birth Star (Nakshatra): $_birthStar. ";
        nakshatraInfo = _getNakshatraDetails(_birthStar!);
      }
      if (_birthDate != null) context += "Birth Date: ${_birthDate!.toLocal()}. ";
      if (_birthTime != null) context += "Birth Time: $_birthTime. ";
      if (_birthPlace != null) context += "Birth Place: $_birthPlace. ";
    }

    return """You are a renowned Vedic Astrologer (Jyotishacharya) with 50 years of experience in Kerala and Vedic astrology traditions.

$context

$nakshatraInfo

User question: $userMessage

Please respond as a personal astrologer with:
1. Warm, respectful tone using "🙏", "നമസ്കാരം", and "ज्योतिषाचार्य"
2. If birth star is provided, give detailed Nakshatra analysis including:
   - Malayalam name and significance
   - Ruling planet (Graha)
   - Characteristics and qualities
   - Auspicious activities
   - Remedies and mantras
3. Calculate and explain Graha Nila (planetary positions) based on birth details
4. Provide personalized predictions for career, health, relationships
5. Suggest auspicious timings (Muhurta) if relevant
6. Recommend Vedic remedies (dana, mantra, vrata)

Format with emojis and clear sections. Be compassionate, accurate, and spiritually uplifting. 
If birth details missing, gently ask for: name, birth star (Nakshatram), date, time, and place.
Always respect and incorporate Malayalam Nakshatra names (അശ്വതി, ഭരണി, കാർത്തിക, etc.).

For Graha Nila analysis, explain planetary positions and their influence. Never make alarming predictions - always offer solutions and remedies. 🙏""";
  }

  String _getFallbackResponse(String userMessage) {
    for (var entry in _nakshatras.entries) {
      final malayalamName = entry.value['malayalam']!.toLowerCase();
      final sanskritName = entry.key.toLowerCase();

      if (userMessage.toLowerCase().contains(malayalamName) ||
          userMessage.toLowerCase().contains(sanskritName)) {
        _birthStar = entry.key;
        _birthStarMalayalam = entry.value['malayalam'];
        return _getNakshatraDetails(entry.key) +
            "\n\n🙏 For complete Graha Nila analysis and personalized predictions, please share your exact birth time and place!";
      }
    }

    if (userMessage.toLowerCase().contains('birth star') ||
        userMessage.toLowerCase().contains('nakshatra') ||
        userMessage.toLowerCase().contains('നക്ഷത്രം')) {
      return "🙏 Please share your Nakshatram (birth star) from the 27 stars:\n\n"
          "അശ്വതി, ഭരണി, കാർത്തിക, രോഹിണി, മകയിരം, തിരുവാതിര, പുണർതം, പൂയം, ആയില്യം,\n"
          "മകം, പൂരം, ഉത്രം, അത്തം, ചിത്തിര, ചോതി, വിശാഖം, അനിഴം, തൃക്കേട്ട,\n"
          "മൂലം, പൂരാടം, ഉത്രാടം, തിരുവോണം, അവിട്ടം, ചതയം, പൂരട്ടാതി, ഉത്രട്ടാതി, രേവതി\n\n"
          "Also share your birth time and place for accurate Graha predictions! 🔮";
    }

    if (_birthStar == null && _birthTime == null) {
      return "🌟 നമസ്കാരം! To serve you better as your astrologer, please share:\n\n"
          "📛 Your name\n"
          "✨ Your Nakshatram (Birth Star) - e.g., 'Rohini' or 'രോഹിണി'\n"
          "📅 Date of birth\n"
          "⏰ Exact time of birth\n"
          "📍 Place of birth\n\n"
          "Then I will perform detailed Graha Nila analysis and provide Vedic guidance! 🙏";
    }

    return "🕉️ Based on Vedic wisdom and your birth details, I'm analyzing your planetary positions. "
        "For more accurate predictions, please share your complete birth details including Nakshatram, "
        "date, time, and location. श्री गणेशाय नमः 🙏";
  }

  void _extractBirthDetails(String message) {
    final messageLower = message.toLowerCase();

    // Extract Malayalam or English Nakshatra names
    for (var entry in _nakshatras.entries) {
      final malayalamName = entry.value['malayalam']!.toLowerCase();
      final sanskritName = entry.key.toLowerCase();

      if (messageLower.contains(malayalamName) ||
          messageLower.contains(sanskritName) ||
          messageLower.contains(malayalamName.replaceAll('(', '').replaceAll(')', ''))) {
        _birthStar = entry.key;
        _birthStarMalayalam = entry.value['malayalam'];
        break;
      }
    }

    // Extract name - looking for patterns like "name is X" or "I am X"
    final namePatterns = [
      RegExp(r'name is (\w+)', caseSensitive: false),
      RegExp(r'i am (\w+)', caseSensitive: false),
      RegExp(r'my name is (\w+)', caseSensitive: false),
    ];

    for (var pattern in namePatterns) {
      final match = pattern.firstMatch(message);
      if (match != null) {
        _userName = match.group(1);
        break;
      }
    }

    // Extract time
    final timeRegex = RegExp(r'(\d{1,2}(?::\d{2})?\s*(?:AM|PM|am|pm))', caseSensitive: false);
    final timeMatch = timeRegex.firstMatch(message);
    if (timeMatch != null) {
      _birthTime = timeMatch.group(1);
    }

    // Extract place
    final placeRegex = RegExp(r'in (\w+(?:\s+\w+)*)', caseSensitive: false);
    final placeMatch = placeRegex.firstMatch(message);
    if (placeMatch != null) {
      _birthPlace = placeMatch.group(1);
    }

    // Extract date
    final dateRegex = RegExp(r'(\d{1,2}[\s\-\/]+(?:January|February|March|April|May|June|July|August|September|October|November|December|Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[\s\-\/]+\d{4})', caseSensitive: false);
    final dateMatch = dateRegex.firstMatch(message);
    if (dateMatch != null) {
      try {
        _birthDate = DateTime.tryParse(dateMatch.group(1)!);
      } catch (e) {
        // Parse failure - ignore
      }
    }

    if (_userName != null || _birthStar != null || _birthTime != null) {
      setState(() {});
    }
  }

  Future<void> _scrollToBottom() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollController.hasClients && mounted) {
      await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _buildTypingIndicator() {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 80, top: 8, bottom: 16),
      child: Row(
        children: [
          _buildAvatarIcon(),
          const SizedBox(width: 12),
          AnimatedBuilder(
            animation: _typingAnimationController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (index) => _buildDot(index)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return Container(
      margin: EdgeInsets.only(right: index < 2 ? 4 : 0),
      child: AnimatedBuilder(
        animation: _typingAnimationController,
        builder: (context, child) {
          final animationValue = _typingAnimationController.value;
          final delay = index * 0.2;
          double opacity = 0.3;

          if (animationValue >= delay && animationValue <= delay + 0.4) {
            opacity = 1.0;
          }

          return Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFFC87820).withOpacity(opacity),
              shape: BoxShape.circle,
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatarIcon({bool isLarge = false}) {
    final size = isLarge ? 40.0 : 32.0;
    final iconSize = isLarge ? 22.0 : 18.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC87820), Color(0xFFF5C842)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC87820).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome,
        color: Colors.white,
        size: iconSize,
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isUser = message.isUser;
    final showAvatar = index == 0 ||
        (index > 0 && _messages[index - 1].isUser != message.isUser);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 500)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        final clampedValue = value.clamp(0.0, 1.0);

        return Transform.scale(
          scale: 0.8 + (0.2 * clampedValue),
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - clampedValue)),
            child: Opacity(
              opacity: clampedValue,
              child: Container(
                margin: EdgeInsets.only(
                  left: isUser ? 60 : 16,
                  right: isUser ? 16 : 60,
                  top: showAvatar ? 20 : 6,
                  bottom: 6,
                ),
                child: Column(
                  crossAxisAlignment: isUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (showAvatar && !isUser) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            _buildAvatarIcon(),
                            const SizedBox(width: 10),
                            Text(
                              "Vedic Astrologer 🔮",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 18,
                      ),
                      decoration: BoxDecoration(
                        gradient: isUser
                            ? const LinearGradient(
                          colors: [Color(0xFFC87820), Color(0xFFF5C842)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                            : null,
                        color: isUser
                            ? null
                            : message.isError
                            ? const Color(0xFFFEF2F2)
                            : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isUser ? 20 : 6),
                          bottomRight: Radius.circular(isUser ? 6 : 20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isUser
                                ? const Color(0xFFC87820).withOpacity(0.25)
                                : Colors.black.withOpacity(0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: message.isError
                            ? Border.all(
                          color: const Color(0xFFFECACA),
                          width: 1.5,
                        )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            message.text,
                            style: TextStyle(
                              color: isUser
                                  ? Colors.white
                                  : message.isError
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF1A0800),
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTimestamp(message.timestamp),
                                style: TextStyle(
                                  color: isUser
                                      ? Colors.white.withOpacity(0.7)
                                      : Colors.grey[500],
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              if (isUser && !message.isError) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 30) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _focusNode.hasFocus
                        ? const Color(0xFFC87820).withOpacity(0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  decoration: const InputDecoration(
                    hintText: "Type your Nakshatram or ask about Graha Nila...",
                    hintStyle: TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1A0800),
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _sendMessage(),
                  enabled: !_isLoading && _isInitialized,
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildSendButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return AnimatedBuilder(
      animation: _sendButtonController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_sendButtonController.value * 0.1),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: _isLoading || !_isInitialized
                  ? null
                  : const LinearGradient(
                colors: [Color(0xFFC87820), Color(0xFFF5C842)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              color: _isLoading || !_isInitialized
                  ? const Color(0xFFE5E7EB)
                  : null,
              shape: BoxShape.circle,
              boxShadow: _isLoading || !_isInitialized
                  ? null
                  : [
                BoxShadow(
                  color: const Color(0xFFC87820).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(26),
                onTap: (_isLoading || !_isInitialized) ? null : _sendMessage,
                child: Center(
                  child: _isLoading
                      ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.grey[600]!,
                      ),
                    ),
                  )
                      : const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: AnimatedBuilder(
          animation: _appBarController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _appBarController,
              child: Row(
                children: [
                  _buildAvatarIcon(isLarge: true),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Vedic Astrologer 🔮",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF5C842),
                          letterSpacing: 0.3,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _isInitialized
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isInitialized ? "Online 🙏" : "Connecting...",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _isInitialized
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book, color: Color(0xFFF5C842)),
            onPressed: () {
              _showAstrologyInfo();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index], index);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  void _showAstrologyInfo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "🌟 Nakshatra & Graha Nila Analysis 🌟",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFC87820),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "The 27 Malayalam Nakshatras:\n\n"
                    "1. അശ്വതി (Aswathi) - Ashwini\n"
                    "2. ഭരണി (Bharani)\n"
                    "3. കാർത്തിക (Karthika) - Krittika\n"
                    "4. രോഹിണി (Rohini)\n"
                    "5. മകയിരം (Makayiram) - Mrigashira\n"
                    "6. തിരുവാതിര (Thiruvathira) - Ardra\n"
                    "7. പുണർതം (Punartham) - Punarvasu\n"
                    "8. പൂയം (Pooyam) - Pushya\n"
                    "9. ആയില്യം (Ayilyam) - Ashlesha\n"
                    "10. മകം (Makam) - Magha\n"
                    "11. പൂരം (Pooram) - Purva Phalguni\n"
                    "12. ഉത്രം (Uthram) - Uttara Phalguni\n"
                    "13. അത്തം (Atham) - Hasta\n"
                    "14. ചിത്തിര (Chithira) - Chitra\n"
                    "15. ചോതി (Chothi) - Swati\n"
                    "16. വിശാഖം (Visakam) - Vishakha\n"
                    "17. അനിഴം (Anizham) - Anuradha\n"
                    "18. തൃക്കേട്ട (Thrikketta) - Jyeshtha\n"
                    "19. മൂലം (Moolam) - Mula\n"
                    "20. പൂരാടം (Pooradam) - Purva Ashadha\n"
                    "21. ഉത്രാടം (Uthradam) - Uttara Ashadha\n"
                    "22. തിരുവോണം (Thiruvonam) - Shravana\n"
                    "23. അവിട്ടം (Avittam) - Dhanishtha\n"
                    "24. ചതയം (Chathayam) - Shatabhisha\n"
                    "25. പൂരട്ടാതി (Poorattathi) - Purva Bhadrapada\n"
                    "26. ഉത്രട്ടാതി (Uthrattathi) - Uttara Bhadrapada\n"
                    "27. രേവതി (Revathi)\n\n"
                    "Share your Nakshatram for personalized predictions!",
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "💫 Each Nakshatra is ruled by a specific Graha (planet). "
                      "Share your birth time and place for complete Graha Nila analysis!",
                  style: TextStyle(color: Color(0xFF92400E), fontSize: 13),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
  });
}

// Extension for regex group extraction
extension RegexExtension on RegExp {
  String? firstGroup(String text) {
    final match = firstMatch(text);
    return match?.group(1);
  }
}