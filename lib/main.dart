import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BornoAbcAdventureApp());
}

class BornoAbcAdventureApp extends StatelessWidget {
  const BornoAbcAdventureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Borno ABC Adventure',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class LearningItem {
  final String question;
  final String correctAnswer;
  final List<String> options;
  final String emoji;
  final String subtitle;

  const LearningItem({
    required this.question,
    required this.correctAnswer,
    required this.options,
    required this.emoji,
    required this.subtitle,
  });
}

class LetterLesson {
  final String symbol;
  final String emoji;
  final String subtitle;

  const LetterLesson({
    required this.symbol,
    required this.emoji,
    required this.subtitle,
  });
}

class CategoryLesson {
  final String name;
  final String emoji;
  final String subtitle;

  const CategoryLesson({
    required this.name,
    required this.emoji,
    required this.subtitle,
  });
}

class HomeModule {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final List<LearningItem> items;

  const HomeModule({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.items,
  });
}

class AudioService {
  static bool enabled = true;

  static final AudioPlayer _musicPlayer = AudioPlayer();
  static final AudioPlayer _effectPlayer = AudioPlayer();

  static Future<void> startBackgroundMusic() async {
    if (!enabled) return;

    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(0.12);
      await _musicPlayer.play(AssetSource('audio/bg_music.wav'));
    } catch (_) {
      // Audio assets are optional during development.
    }
  }

  static Future<void> stopBackgroundMusic() async {
    try {
      await _musicPlayer.stop();
    } catch (_) {
      // Ignore audio stop errors.
    }
  }

  static Future<void> setEnabled(bool value) async {
    enabled = value;

    if (enabled) {
      await startBackgroundMusic();
      await tap();
    } else {
      await stopBackgroundMusic();
    }
  }

  static Future<void> tap() async {
    if (!enabled) return;
    await _playEffect(
      assetPath: 'audio/tap.wav',
      fallback: SystemSoundType.click,
      volume: 0.35,
    );
  }

  static Future<void> success() async {
    if (!enabled) return;
    await _playEffect(
      assetPath: 'audio/correct.wav',
      fallback: SystemSoundType.alert,
      volume: 0.55,
    );
  }

  static Future<void> error() async {
    if (!enabled) return;
    await _playEffect(
      assetPath: 'audio/wrong.wav',
      fallback: SystemSoundType.click,
      volume: 0.45,
    );
  }

  static Future<void> _playEffect({
    required String assetPath,
    required SystemSoundType fallback,
    required double volume,
  }) async {
    try {
      await _effectPlayer.stop();
      await _effectPlayer.setVolume(volume);
      await _effectPlayer.play(AssetSource(assetPath));
    } catch (_) {
      await SystemSound.play(fallback);
    }
  }
}

List<String> _buildOptions(List<String> pool, int correctIndex) {
  final correctAnswer = pool[correctIndex];
  final options = <String>[correctAnswer];

  var step = 1;
  while (options.length < 4) {
    final next = pool[(correctIndex + step) % pool.length];
    if (!options.contains(next)) {
      options.add(next);
    }
    step++;
  }

  final shift = correctIndex % options.length;
  return [
    ...options.skip(shift),
    ...options.take(shift),
  ];
}

List<LearningItem> buildLetterQuizItems({
  required List<LetterLesson> lessons,
  required String questionPrefix,
}) {
  final symbols = lessons.map((lesson) => lesson.symbol).toList();

  return List.generate(lessons.length, (index) {
    final lesson = lessons[index];

    return LearningItem(
      question: '$questionPrefix "${lesson.symbol}"?',
      correctAnswer: lesson.symbol,
      options: _buildOptions(symbols, index),
      emoji: lesson.emoji,
      subtitle: lesson.subtitle,
    );
  });
}

List<LearningItem> buildNameQuizItems({
  required List<CategoryLesson> lessons,
  required String questionPrefix,
}) {
  final names = lessons.map((lesson) => lesson.name).toList();

  return List.generate(lessons.length, (index) {
    final lesson = lessons[index];

    return LearningItem(
      question: questionPrefix,
      correctAnswer: lesson.name,
      options: _buildOptions(names, index),
      emoji: lesson.emoji,
      subtitle: lesson.subtitle,
    );
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const List<LetterLesson> banglaVowelLessons = [
    LetterLesson(symbol: 'অ', emoji: '🐍', subtitle: 'অ দিয়ে অজগর'),
    LetterLesson(symbol: 'আ', emoji: '🥭', subtitle: 'আ দিয়ে আম'),
    LetterLesson(symbol: 'ই', emoji: '🐭', subtitle: 'ই দিয়ে ইঁদুর'),
    LetterLesson(symbol: 'ঈ', emoji: '🦅', subtitle: 'ঈ দিয়ে ঈগল'),
    LetterLesson(symbol: 'উ', emoji: '🐪', subtitle: 'উ দিয়ে উট'),
    LetterLesson(symbol: 'ঊ', emoji: '🌅', subtitle: 'ঊ দিয়ে ঊষা'),
    LetterLesson(symbol: 'ঋ', emoji: '🧘', subtitle: 'ঋ দিয়ে ঋষি'),
    LetterLesson(symbol: 'এ', emoji: '🎸', subtitle: 'এ দিয়ে একতারা'),
    LetterLesson(symbol: 'ঐ', emoji: '🐘', subtitle: 'ঐ দিয়ে ঐরাবত'),
    LetterLesson(symbol: 'ও', emoji: '🥔', subtitle: 'ও দিয়ে ওল'),
    LetterLesson(symbol: 'ঔ', emoji: '💊', subtitle: 'ঔ দিয়ে ঔষধ'),
  ];

  static const List<LetterLesson> banglaConsonantLessons = [
    LetterLesson(symbol: 'ক', emoji: '🐦', subtitle: 'ক দিয়ে কাক'),
    LetterLesson(symbol: 'খ', emoji: '🐰', subtitle: 'খ দিয়ে খরগোশ'),
    LetterLesson(symbol: 'গ', emoji: '🐮', subtitle: 'গ দিয়ে গরু'),
    LetterLesson(symbol: 'ঘ', emoji: '🐴', subtitle: 'ঘ দিয়ে ঘোড়া'),
    LetterLesson(symbol: 'ঙ', emoji: '🎨', subtitle: 'রঙ শব্দে ঙ'),
    LetterLesson(symbol: 'চ', emoji: '🌙', subtitle: 'চ দিয়ে চাঁদ'),
    LetterLesson(symbol: 'ছ', emoji: '☂️', subtitle: 'ছ দিয়ে ছাতা'),
    LetterLesson(symbol: 'জ', emoji: '🚢', subtitle: 'জ দিয়ে জাহাজ'),
    LetterLesson(symbol: 'ঝ', emoji: '🧹', subtitle: 'ঝ দিয়ে ঝাড়ু'),
    LetterLesson(symbol: 'ঞ', emoji: '🧠', subtitle: 'জ্ঞান শব্দে ঞ'),
    LetterLesson(symbol: 'ট', emoji: '🍅', subtitle: 'ট দিয়ে টমেটো'),
    LetterLesson(symbol: 'ঠ', emoji: '🛺', subtitle: 'ঠ দিয়ে ঠেলা'),
    LetterLesson(symbol: 'ড', emoji: '🥣', subtitle: 'ড দিয়ে ডাল'),
    LetterLesson(symbol: 'ঢ', emoji: '🥁', subtitle: 'ঢ দিয়ে ঢাক'),
    LetterLesson(symbol: 'ণ', emoji: '💎', subtitle: 'মণি শব্দে ণ'),
    LetterLesson(symbol: 'ত', emoji: '🌴', subtitle: 'ত দিয়ে তাল'),
    LetterLesson(symbol: 'থ', emoji: '🍽️', subtitle: 'থ দিয়ে থালা'),
    LetterLesson(symbol: 'দ', emoji: '🚪', subtitle: 'দ দিয়ে দরজা'),
    LetterLesson(symbol: 'ধ', emoji: '🌾', subtitle: 'ধ দিয়ে ধান'),
    LetterLesson(symbol: 'ন', emoji: '🚤', subtitle: 'ন দিয়ে নৌকা'),
    LetterLesson(symbol: 'প', emoji: '🐦', subtitle: 'প দিয়ে পাখি'),
    LetterLesson(symbol: 'ফ', emoji: '🌸', subtitle: 'ফ দিয়ে ফুল'),
    LetterLesson(symbol: 'ব', emoji: '⚽', subtitle: 'ব দিয়ে বল'),
    LetterLesson(symbol: 'ভ', emoji: '🐻', subtitle: 'ভ দিয়ে ভালুক'),
    LetterLesson(symbol: 'ম', emoji: '🐟', subtitle: 'ম দিয়ে মাছ'),
    LetterLesson(symbol: 'য', emoji: '🪄', subtitle: 'য দিয়ে যাদু'),
    LetterLesson(symbol: 'র', emoji: '🎨', subtitle: 'র দিয়ে রঙ'),
    LetterLesson(symbol: 'ল', emoji: '🍋', subtitle: 'ল দিয়ে লেবু'),
    LetterLesson(symbol: 'শ', emoji: '🌺', subtitle: 'শ দিয়ে শাপলা'),
    LetterLesson(symbol: 'ষ', emoji: '🐂', subtitle: 'ষ দিয়ে ষাঁড়'),
    LetterLesson(symbol: 'স', emoji: '🐍', subtitle: 'স দিয়ে সাপ'),
    LetterLesson(symbol: 'হ', emoji: '🦆', subtitle: 'হ দিয়ে হাঁস'),
    LetterLesson(symbol: 'ড়', emoji: '🚗', subtitle: 'গাড়ি শব্দে ড়'),
    LetterLesson(symbol: 'ঢ়', emoji: '🌧️', subtitle: 'আষাঢ় শব্দে ঢ়'),
    LetterLesson(symbol: 'য়', emoji: '🤲', subtitle: 'দয়া শব্দে য়'),
    LetterLesson(symbol: 'ৎ', emoji: '✅', subtitle: 'সৎ শব্দে ৎ'),
    LetterLesson(symbol: 'ং', emoji: '🎨', subtitle: 'রং শব্দে ং'),
    LetterLesson(symbol: 'ঃ', emoji: '😔', subtitle: 'দুঃখ শব্দে ঃ'),
    LetterLesson(symbol: 'ঁ', emoji: '🌙', subtitle: 'চাঁদ শব্দে ঁ'),
  ];

  static const List<LetterLesson> englishLetterLessons = [
    LetterLesson(symbol: 'A', emoji: '🍎', subtitle: 'A for Apple'),
    LetterLesson(symbol: 'B', emoji: '⚽', subtitle: 'B for Ball'),
    LetterLesson(symbol: 'C', emoji: '🐱', subtitle: 'C for Cat'),
    LetterLesson(symbol: 'D', emoji: '🐶', subtitle: 'D for Dog'),
    LetterLesson(symbol: 'E', emoji: '🥚', subtitle: 'E for Egg'),
    LetterLesson(symbol: 'F', emoji: '🐟', subtitle: 'F for Fish'),
    LetterLesson(symbol: 'G', emoji: '🍇', subtitle: 'G for Grapes'),
    LetterLesson(symbol: 'H', emoji: '🏠', subtitle: 'H for House'),
    LetterLesson(symbol: 'I', emoji: '🍦', subtitle: 'I for Ice Cream'),
    LetterLesson(symbol: 'J', emoji: '🫙', subtitle: 'J for Jar'),
    LetterLesson(symbol: 'K', emoji: '🪁', subtitle: 'K for Kite'),
    LetterLesson(symbol: 'L', emoji: '🦁', subtitle: 'L for Lion'),
    LetterLesson(symbol: 'M', emoji: '🐵', subtitle: 'M for Monkey'),
    LetterLesson(symbol: 'N', emoji: '🪺', subtitle: 'N for Nest'),
    LetterLesson(symbol: 'O', emoji: '🍊', subtitle: 'O for Orange'),
    LetterLesson(symbol: 'P', emoji: '🦜', subtitle: 'P for Parrot'),
    LetterLesson(symbol: 'Q', emoji: '👑', subtitle: 'Q for Queen'),
    LetterLesson(symbol: 'R', emoji: '🐰', subtitle: 'R for Rabbit'),
    LetterLesson(symbol: 'S', emoji: '⭐', subtitle: 'S for Star'),
    LetterLesson(symbol: 'T', emoji: '🌳', subtitle: 'T for Tree'),
    LetterLesson(symbol: 'U', emoji: '☂️', subtitle: 'U for Umbrella'),
    LetterLesson(symbol: 'V', emoji: '🚐', subtitle: 'V for Van'),
    LetterLesson(symbol: 'W', emoji: '⌚', subtitle: 'W for Watch'),
    LetterLesson(symbol: 'X', emoji: '🎼', subtitle: 'X for Xylophone'),
    LetterLesson(symbol: 'Y', emoji: '🛥️', subtitle: 'Y for Yacht'),
    LetterLesson(symbol: 'Z', emoji: '🦓', subtitle: 'Z for Zebra'),
  ];

static const List<CategoryLesson> birdLessons = [
  CategoryLesson(name: 'কাক', emoji: '⚫🐦', subtitle: 'কালো রঙের পাখি'),
  CategoryLesson(name: 'দোয়েল', emoji: '⚪🐦', subtitle: 'বাংলাদেশের জাতীয় পাখি'),
  CategoryLesson(name: 'ময়না', emoji: '🟡🐦', subtitle: 'হলুদ-কালো সুন্দর পাখি'),
  CategoryLesson(name: 'টিয়া', emoji: '🟢🦜', subtitle: 'সবুজ রঙের পাখি'),
  CategoryLesson(name: 'কবুতর', emoji: '⚪🕊️', subtitle: 'শান্তির প্রতীক পাখি'),
  CategoryLesson(name: 'হাঁস', emoji: '🟡🦆', subtitle: 'জলাশয়ের পাখি'),
  CategoryLesson(name: 'মুরগি', emoji: '🔴🐔', subtitle: 'গৃহপালিত পাখি'),
  CategoryLesson(name: 'ঈগল', emoji: '🟤🦅', subtitle: 'শিকারি পাখি'),
  CategoryLesson(name: 'পেঁচা', emoji: '🟤🦉', subtitle: 'রাতের পাখি'),
  CategoryLesson(name: 'চড়ুই', emoji: '🤎🐤', subtitle: 'ছোট পাখি'),
  CategoryLesson(name: 'বক', emoji: '⚪🦢', subtitle: 'সাদা জলাশয়ের পাখি'),
  CategoryLesson(name: 'কোকিল', emoji: '⚫🎵', subtitle: 'মিষ্টি স্বরের পাখি'),
];

  static const List<CategoryLesson> animalLessons = [
    CategoryLesson(name: 'গরু', emoji: '🐮', subtitle: 'পশু চিনুন'),
    CategoryLesson(name: 'ছাগল', emoji: '🐐', subtitle: 'পশু চিনুন'),
    CategoryLesson(name: 'ভেড়া', emoji: '🐑', subtitle: 'পশু চিনুন'),
    CategoryLesson(name: 'ঘোড়া', emoji: '🐴', subtitle: 'পশু চিনুন'),
    CategoryLesson(name: 'হাতি', emoji: '🐘', subtitle: 'বড় পশু'),
    CategoryLesson(name: 'বাঘ', emoji: '🐯', subtitle: 'বনের পশু'),
    CategoryLesson(name: 'সিংহ', emoji: '🦁', subtitle: 'বনের পশু'),
    CategoryLesson(name: 'বানর', emoji: '🐵', subtitle: 'পশু চিনুন'),
    CategoryLesson(name: 'কুকুর', emoji: '🐶', subtitle: 'গৃহপালিত পশু'),
    CategoryLesson(name: 'বিড়াল', emoji: '🐱', subtitle: 'গৃহপালিত পশু'),
    CategoryLesson(name: 'খরগোশ', emoji: '🐰', subtitle: 'পশু চিনুন'),
    CategoryLesson(name: 'হরিণ', emoji: '🦌', subtitle: 'বনের পশু'),
  ];

  static const List<CategoryLesson> fishLessons = [
    CategoryLesson(name: 'রুই', emoji: '🐟', subtitle: 'মাছ চিনুন'),
    CategoryLesson(name: 'কাতলা', emoji: '🐟', subtitle: 'মাছ চিনুন'),
    CategoryLesson(name: 'ইলিশ', emoji: '🐟', subtitle: 'বাংলাদেশের জাতীয় মাছ'),
    CategoryLesson(name: 'পুঁটি', emoji: '🐟', subtitle: 'ছোট মাছ'),
    CategoryLesson(name: 'মাগুর', emoji: '🐟', subtitle: 'মাছ চিনুন'),
    CategoryLesson(name: 'শিং', emoji: '🐟', subtitle: 'মাছ চিনুন'),
    CategoryLesson(name: 'কৈ', emoji: '🐟', subtitle: 'মাছ চিনুন'),
    CategoryLesson(name: 'চিংড়ি', emoji: '🦐', subtitle: 'জলজ প্রাণী'),
    CategoryLesson(name: 'তেলাপিয়া', emoji: '🐟', subtitle: 'মাছ চিনুন'),
    CategoryLesson(name: 'টুনা', emoji: '🐟', subtitle: 'মাছ চিনুন'),
  ];

  static final List<LearningItem> banglaVowels = buildLetterQuizItems(
    lessons: banglaVowelLessons,
    questionPrefix: 'কোনটি',
  );

  static final List<LearningItem> banglaConsonants = buildLetterQuizItems(
    lessons: banglaConsonantLessons,
    questionPrefix: 'কোনটি',
  );

  static final List<LearningItem> englishLetters = buildLetterQuizItems(
    lessons: englishLetterLessons,
    questionPrefix: 'Find letter',
  );

  static final List<LearningItem> birds = buildNameQuizItems(
    lessons: birdLessons,
    questionPrefix: 'এই পাখিটির নাম কোনটি?',
  );

  static final List<LearningItem> animals = buildNameQuizItems(
    lessons: animalLessons,
    questionPrefix: 'এই পশুটির নাম কোনটি?',
  );

  static final List<LearningItem> fish = buildNameQuizItems(
    lessons: fishLessons,
    questionPrefix: 'এই মাছটির নাম কোনটি?',
  );

  static const List<LearningItem> numbers = [
    LearningItem(
      question: 'How many apples?',
      correctAnswer: '3',
      options: ['1', '2', '3', '4'],
      emoji: '🍎🍎🍎',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many stars?',
      correctAnswer: '5',
      options: ['2', '4', '5', '6'],
      emoji: '⭐⭐⭐⭐⭐',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many balls?',
      correctAnswer: '2',
      options: ['2', '3', '4', '5'],
      emoji: '⚽⚽',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many bananas?',
      correctAnswer: '4',
      options: ['1', '3', '4', '5'],
      emoji: '🍌🍌🍌🍌',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many flowers?',
      correctAnswer: '6',
      options: ['4', '5', '6', '7'],
      emoji: '🌸🌸🌸🌸🌸🌸',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many fish?',
      correctAnswer: '7',
      options: ['5', '6', '7', '8'],
      emoji: '🐟🐟🐟🐟🐟🐟🐟',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many birds?',
      correctAnswer: '8',
      options: ['6', '7', '8', '9'],
      emoji: '🐦🐦🐦🐦🐦🐦🐦🐦',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many mangoes?',
      correctAnswer: '9',
      options: ['7', '8', '9', '10'],
      emoji: '🥭🥭🥭🥭🥭🥭🥭🥭🥭',
      subtitle: 'Count and choose the right number',
    ),
    LearningItem(
      question: 'How many hearts?',
      correctAnswer: '10',
      options: ['8', '9', '10', '11'],
      emoji: '💛💛💛💛💛💛💛💛💛💛',
      subtitle: 'Count and choose the right number',
    ),
  ];

  static const List<LearningItem> colorsShapes = [
    LearningItem(
      question: 'Which one is Red?',
      correctAnswer: 'Red',
      options: ['Blue', 'Green', 'Red', 'Yellow'],
      emoji: '🔴',
      subtitle: 'Learn colors',
    ),
    LearningItem(
      question: 'Which one is Blue?',
      correctAnswer: 'Blue',
      options: ['Red', 'Blue', 'Green', 'Black'],
      emoji: '🔵',
      subtitle: 'Learn colors',
    ),
    LearningItem(
      question: 'Which one is Green?',
      correctAnswer: 'Green',
      options: ['Yellow', 'Red', 'Green', 'Blue'],
      emoji: '🟢',
      subtitle: 'Learn colors',
    ),
    LearningItem(
      question: 'Which one is Yellow?',
      correctAnswer: 'Yellow',
      options: ['Green', 'Yellow', 'Red', 'Blue'],
      emoji: '🟡',
      subtitle: 'Learn colors',
    ),
    LearningItem(
      question: 'Which one is Circle?',
      correctAnswer: 'Circle',
      options: ['Square', 'Circle', 'Triangle', 'Star'],
      emoji: '⭕',
      subtitle: 'Learn shapes',
    ),
    LearningItem(
      question: 'Which one is Square?',
      correctAnswer: 'Square',
      options: ['Circle', 'Triangle', 'Square', 'Star'],
      emoji: '◼️',
      subtitle: 'Learn shapes',
    ),
    LearningItem(
      question: 'Which one is Triangle?',
      correctAnswer: 'Triangle',
      options: ['Circle', 'Square', 'Triangle', 'Star'],
      emoji: '🔺',
      subtitle: 'Learn shapes',
    ),
    LearningItem(
      question: 'Which one is Star?',
      correctAnswer: 'Star',
      options: ['Circle', 'Square', 'Star', 'Triangle'],
      emoji: '⭐',
      subtitle: 'Learn shapes',
    ),
  ];

  static const List<LearningItem> fruits = [
    LearningItem(
      question: 'Which one is Apple?',
      correctAnswer: 'Apple',
      options: ['Apple', 'Mango', 'Banana', 'Orange'],
      emoji: '🍎',
      subtitle: 'Learn fruits',
    ),
    LearningItem(
      question: 'Which one is Mango?',
      correctAnswer: 'Mango',
      options: ['Banana', 'Mango', 'Apple', 'Grape'],
      emoji: '🥭',
      subtitle: 'Learn fruits',
    ),
    LearningItem(
      question: 'Which one is Banana?',
      correctAnswer: 'Banana',
      options: ['Orange', 'Apple', 'Banana', 'Mango'],
      emoji: '🍌',
      subtitle: 'Learn fruits',
    ),
    LearningItem(
      question: 'Which one is Orange?',
      correctAnswer: 'Orange',
      options: ['Apple', 'Orange', 'Grape', 'Mango'],
      emoji: '🍊',
      subtitle: 'Learn fruits',
    ),
    LearningItem(
      question: 'Which one is Grapes?',
      correctAnswer: 'Grapes',
      options: ['Banana', 'Apple', 'Grapes', 'Orange'],
      emoji: '🍇',
      subtitle: 'Learn fruits',
    ),
    LearningItem(
      question: 'Which one is Watermelon?',
      correctAnswer: 'Watermelon',
      options: ['Apple', 'Watermelon', 'Mango', 'Grapes'],
      emoji: '🍉',
      subtitle: 'Learn fruits',
    ),
  ];

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool soundEnabled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AudioService.startBackgroundMusic();
    });
  }

  @override
  void dispose() {
    AudioService.stopBackgroundMusic();
    super.dispose();
  }

  void toggleSound() {
    setState(() {
      soundEnabled = !soundEnabled;
    });
    AudioService.setEnabled(soundEnabled);
  }

  void openQuiz({
    required String title,
    required List<LearningItem> items,
  }) {
    AudioService.tap();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          title: title,
          items: items,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modules = [
      HomeModule(
        title: 'স্বরবর্ণ',
        subtitle: 'অ থেকে ঔ',
        emoji: '🔡',
        color: const Color(0xFF6C63FF),
        items: HomeScreen.banglaVowels,
      ),
      HomeModule(
        title: 'ব্যঞ্জনবর্ণ',
        subtitle: 'ক থেকে শেষ',
        emoji: '📘',
        color: const Color(0xFF3B82F6),
        items: HomeScreen.banglaConsonants,
      ),
      HomeModule(
        title: 'English ABC',
        subtitle: 'A to Z learning',
        emoji: '🔤',
        color: const Color(0xFF00A6A6),
        items: HomeScreen.englishLetters,
      ),
      HomeModule(
        title: 'Numbers',
        subtitle: 'Counting game',
        emoji: '🔢',
        color: const Color(0xFFFF8C42),
        items: HomeScreen.numbers,
      ),
      HomeModule(
        title: 'Colors & Shapes',
        subtitle: 'Color shape quiz',
        emoji: '🎨',
        color: const Color(0xFFEF476F),
        items: HomeScreen.colorsShapes,
      ),
      HomeModule(
        title: 'পাখি',
        subtitle: 'পাখির নাম শিখি',
        emoji: '🦜',
        color: const Color(0xFF8B5CF6),
        items: HomeScreen.birds,
      ),
      HomeModule(
        title: 'পশু',
        subtitle: 'পশুর নাম শিখি',
        emoji: '🐾',
        color: const Color(0xFF118AB2),
        items: HomeScreen.animals,
      ),
      HomeModule(
        title: 'মাছ',
        subtitle: 'মাছের নাম শিখি',
        emoji: '🐟',
        color: const Color(0xFF0EA5E9),
        items: HomeScreen.fish,
      ),
      HomeModule(
        title: 'Fruits',
        subtitle: 'Fruit learning quiz',
        emoji: '🍎',
        color: const Color(0xFF06D6A0),
        items: HomeScreen.fruits,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E8),
      body: Stack(
        children: [
          const AnimatedLearningBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 760;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1060),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeaderSection(
                            soundEnabled: soundEnabled,
                            onSoundTap: toggleSound,
                          ),
                          const SizedBox(height: 24),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: isWide ? 3 : 1,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: isWide ? 1.75 : 2.6,
                            children: List.generate(modules.length, (index) {
                              final module = modules[index];

                              return LearningCard(
                                title: module.title,
                                subtitle: module.subtitle,
                                emoji: module.emoji,
                                color: module.color,
                                delay: index * 70,
                                onTap: () => openQuiz(
                                  title: module.title,
                                  items: module.items,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 18),
                          ParentZoneButton(
                            onTap: () {
                              AudioService.tap();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ParentZoneScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


class AnimatedLearningBackground extends StatefulWidget {
  const AnimatedLearningBackground({super.key});

  @override
  State<AnimatedLearningBackground> createState() =>
      _AnimatedLearningBackgroundState();
}

class _AnimatedLearningBackgroundState extends State<AnimatedLearningBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: BubbleBackgroundPainter(controller.value),
          );
        },
      ),
    );
  }
}

class BubbleBackgroundPainter extends CustomPainter {
  final double progress;

  BubbleBackgroundPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final bubbles = [
      _Bubble(0.10, 0.20, 36, const Color(0x336C63FF)),
      _Bubble(0.86, 0.16, 48, const Color(0x3300A6A6)),
      _Bubble(0.14, 0.76, 44, const Color(0x33FF8C42)),
      _Bubble(0.78, 0.72, 54, const Color(0x33EF476F)),
      _Bubble(0.52, 0.10, 26, const Color(0x3306D6A0)),
      _Bubble(0.40, 0.86, 32, const Color(0x33118AB2)),
    ];

    for (final bubble in bubbles) {
      final wave = sin((progress * 2 * pi) + bubble.x * pi);
      final dx = bubble.x * size.width + wave * 14;
      final dy = bubble.y * size.height + cos(progress * 2 * pi) * 10;
      paint.color = bubble.color;
      canvas.drawCircle(Offset(dx, dy), bubble.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BubbleBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _Bubble {
  final double x;
  final double y;
  final double radius;
  final Color color;

  const _Bubble(this.x, this.y, this.radius, this.color);
}

class HeaderSection extends StatelessWidget {
  final bool soundEnabled;
  final VoidCallback onSoundTap;

  const HeaderSection({
    super.key,
    required this.soundEnabled,
    required this.onSoundTap,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.94, end: 1.0),
      duration: const Duration(milliseconds: 550),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🌈 Borno ABC Adventure',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D2A4A),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Safe offline learning game for kids',
                    style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF5F5B7A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: onSoundTap,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                minimumSize: const Size(54, 54),
              ),
              icon: Icon(
                soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LearningCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const LearningCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  State<LearningCard> createState() => _LearningCardState();
}

class _LearningCardState extends State<LearningCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<double> scaleAnimation;
  bool pressed = false;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 650 + widget.delay),
    );

    scaleAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.forward();
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void setPressed(bool value) {
    setState(() {
      pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.72, end: 1.0).animate(scaleAnimation),
      child: AnimatedScale(
        scale: pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Material(
          color: widget.color,
          borderRadius: BorderRadius.circular(26),
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: widget.onTap,
            onTapDown: (_) => setPressed(true),
            onTapCancel: () => setPressed(false),
            onTapUp: (_) => setPressed(false),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Hero(
                    tag: widget.title,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        widget.emoji,
                        style: const TextStyle(fontSize: 42),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ParentZoneButton extends StatelessWidget {
  final VoidCallback onTap;

  const ParentZoneButton({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2D2A4A),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Icon(Icons.family_restroom_rounded, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Parent Zone',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  final String title;
  final List<LearningItem> items;

  const QuizScreen({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int currentIndex = 0;
  int score = 0;
  String? selectedAnswer;
  bool answered = false;

  late final AnimationController questionController;
  late final AnimationController celebrationController;
  late Animation<double> questionAnimation;

  LearningItem get currentItem => widget.items[currentIndex];

  @override
  void initState() {
    super.initState();

    questionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    questionAnimation = CurvedAnimation(
      parent: questionController,
      curve: Curves.easeOutBack,
    );

    questionController.forward();
  }

  @override
  void dispose() {
    questionController.dispose();
    celebrationController.dispose();
    super.dispose();
  }

  void chooseAnswer(String answer) {
    if (answered) return;

    final isCorrect = answer == currentItem.correctAnswer;

    setState(() {
      selectedAnswer = answer;
      answered = true;
      if (isCorrect) {
        score++;
      }
    });

    if (isCorrect) {
      AudioService.success();
      celebrationController.forward(from: 0);
    } else {
      AudioService.error();
    }
  }

  void goNext() {
    AudioService.tap();

    if (currentIndex < widget.items.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
        answered = false;
      });
      questionController.forward(from: 0);
      celebrationController.reset();
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => ResultDialog(
          score: score,
          total: widget.items.length,
          onRestart: () {
            AudioService.tap();
            Navigator.pop(context);
            setState(() {
              currentIndex = 0;
              score = 0;
              selectedAnswer = null;
              answered = false;
            });
            questionController.forward(from: 0);
            celebrationController.reset();
          },
          onHome: () {
            AudioService.tap();
            Navigator.pop(context);
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = currentIndex + 1;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF7FF),
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '⭐ $score',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D2A4A),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          const AnimatedLearningBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: progress / widget.items.length,
                              minHeight: 12,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '$progress/${widget.items.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Expanded(
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.92, end: 1.0)
                              .animate(questionAnimation),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 330),
                                  transitionBuilder: (child, animation) {
                                    return ScaleTransition(
                                      scale: animation,
                                      child: child,
                                    );
                                  },
                                  child: Text(
                                    currentItem.emoji,
                                    key: ValueKey(
                                      '${currentItem.emoji}-$currentIndex',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 68),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  currentItem.subtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Color(0xFF5F5B7A),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  currentItem.question,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF2D2A4A),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Expanded(
                                  child: GridView.count(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 2.35,
                                    children: currentItem.options.map((option) {
                                      final isCorrect =
                                          option == currentItem.correctAnswer;
                                      final isSelected =
                                          option == selectedAnswer;

                                      Color buttonColor =
                                          const Color(0xFFF5F3FF);
                                      Color borderColor =
                                          const Color(0xFFDED8FF);

                                      if (answered && isCorrect) {
                                        buttonColor =
                                            const Color(0xFFDFF8E8);
                                        borderColor =
                                            const Color(0xFF35C46A);
                                      } else if (answered && isSelected) {
                                        buttonColor =
                                            const Color(0xFFFFE3E3);
                                        borderColor =
                                            const Color(0xFFFF5B5B);
                                      }

                                      return AnswerOptionButton(
                                        label: option,
                                        backgroundColor: buttonColor,
                                        borderColor: borderColor,
                                        onTap: () => chooseAnswer(option),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                if (answered)
                                  Column(
                                    children: [
                                      Text(
                                        selectedAnswer ==
                                                currentItem.correctAnswer
                                            ? 'Great job! ⭐'
                                            : 'Try again next time 😊',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: selectedAnswer ==
                                                  currentItem.correctAnswer
                                              ? const Color(0xFF189A46)
                                              : const Color(0xFFE14747),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 54,
                                        child: ElevatedButton(
                                          onPressed: goNext,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF6C63FF),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                          ),
                                          child: Text(
                                            currentIndex <
                                                    widget.items.length - 1
                                                ? 'Next'
                                                : 'See Result',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: celebrationController,
              builder: (context, child) {
                return CelebrationStars(progress: celebrationController.value);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CelebrationStars extends StatelessWidget {
  final double progress;

  const CelebrationStars({
    super.key,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    if (progress == 0) {
      return const SizedBox.shrink();
    }

    final stars = List.generate(10, (index) {
      final angle = (index / 10) * 2 * pi;
      final distance = 130 * progress;
      final dx = cos(angle) * distance;
      final dy = sin(angle) * distance;
      final opacity = (1 - progress).clamp(0.0, 1.0);

      return Positioned(
        left: MediaQuery.of(context).size.width / 2 + dx,
        top: MediaQuery.of(context).size.height / 2 + dy,
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: 0.7 + progress,
            child: const Text(
              '⭐',
              style: TextStyle(fontSize: 30),
            ),
          ),
        ),
      );
    });

    return Stack(children: stars);
  }
}

class AnswerOptionButton extends StatefulWidget {
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;

  const AnswerOptionButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  State<AnswerOptionButton> createState() => _AnswerOptionButtonState();
}

class _AnswerOptionButtonState extends State<AnswerOptionButton> {
  bool pressed = false;

  void setPressed(bool value) {
    setState(() {
      pressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: pressed ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Material(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: widget.onTap,
          onTapDown: (_) => setPressed(true),
          onTapCancel: () => setPressed(false),
          onTapUp: (_) => setPressed(false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: widget.borderColor, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2D2A4A),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ResultDialog extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const ResultDialog({
    super.key,
    required this.score,
    required this.total,
    required this.onRestart,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();
    final message = percentage >= 80
        ? 'Excellent learning!'
        : percentage >= 50
            ? 'Good job, keep practicing!'
            : 'Nice try, play again!';

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: const Text(
        '🎉 Well Done!',
        style: TextStyle(fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '⭐',
            style: TextStyle(fontSize: 54),
          ),
          const SizedBox(height: 8),
          Text(
            'Your score is $score out of $total.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF5F5B7A),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onHome,
          child: const Text('Home'),
        ),
        ElevatedButton(
          onPressed: onRestart,
          child: const Text('Play Again'),
        ),
      ],
    );
  }
}

class ParentZoneScreen extends StatelessWidget {
  const ParentZoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7E8),
      appBar: AppBar(
        title: const Text('Parent Zone'),
        backgroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          const AnimatedLearningBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoBox(
                        title: 'About this app',
                        text:
                            'Borno ABC Adventure is a safe offline learning game for kids. It helps children learn Bangla vowels, Bangla consonants, English ABC, numbers, colors, shapes, birds, animals, fish, and fruits through simple quiz activities.',
                      ),
                      SizedBox(height: 14),
                      InfoBox(
                        title: 'Privacy',
                        text:
                            'This app does not collect personal data. It does not require login, location, camera, microphone, contact, or payment information.',
                      ),
                      SizedBox(height: 14),
                      InfoBox(
                        title: 'Safety',
                        text:
                            'The first version has no ads, no chat, no user-generated content, and no external unsafe links.',
                      ),
                      SizedBox(height: 14),
                      InfoBox(
                        title: 'Offline Learning',
                        text:
                            'All lessons are available offline. Background music and local audio assets will be added in the next step.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoBox extends StatelessWidget {
  final String title;
  final String text;

  const InfoBox({
    super.key,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D2A4A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Color(0xFF5F5B7A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}