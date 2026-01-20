import '../models/quiz_category.dart';
import '../models/quiz_question.dart';

class QuizData {
  static final List<String> funFacts = [
    "Did you know? Mosasaurs were actually giant lizards, not dinosaurs!",
    "Shark teeth fossils turn black because they absorb minerals from the seabed over millions of years.",
    "The Netherlands was completely underwater during the age of dinosaurs!",
  ];

  static final List<QuizCategory> categories = [
    QuizCategory(
      id: 'detective',
      name: 'Fossil Detective',
      icon: '🔍',
      description: 'Learn to identify fossils step by step',
      totalQuestions: 10,
      completedQuestions: 2,
    ),
    QuizCategory(
      id: 'location',
      name: 'Location & Timing',
      icon: '📍',
      description: 'Discover the best places and times to hunt',
      totalQuestions: 10,
      completedQuestions: 0,
    ),
    QuizCategory(
      id: 'artifact',
      name: 'Fossil vs Artifact',
      icon: '⚖️',
      description: 'Know what you can keep and what to report',
      totalQuestions: 10,
      completedQuestions: 0,
    ),
    QuizCategory(
      id: 'confusion',
      name: 'Common Confusions',
      icon: '❓',
      description: 'Avoid mistaking rocks for fossils',
      totalQuestions: 10,
      completedQuestions: 0,
    ),
    QuizCategory(
      id: 'anatomy',
      name: 'Anatomy & Identification',
      icon: '🦴',
      description: 'Understand fossil structures',
      totalQuestions: 10,
      completedQuestions: 0,
    ),
    QuizCategory(
      id: 'ecosystem',
      name: 'Ecosystem Explorer',
      icon: '🌊',
      description: 'Learn about ancient environments',
      totalQuestions: 10,
      completedQuestions: 0,
    ),
  ];

  static final List<QuizQuestion> questions = [
    // Fossil Detective - 2 questions
    QuizQuestion(
      id: 'det_1',
      categoryId: 'detective',
      questionText:
          "You discovered a small curved tooth, about 2cm long. It's black, shiny, and has tiny serrations on the edges. You're on a North Sea beach. What's your best guess?",
      options: [
        "A. Mosasaur tooth",
        "B. Small shark tooth",
        "C. Prehistoric crocodile",
        "D. Modern fish tooth",
      ],
      correctAnswerIndex: 1,
      explanation:
          "Shark teeth found on Dutch beaches are typically black and shiny due to mineralization. The tiny serrations are a key identifying feature. Mosasaur teeth tend to be more cone-shaped.",
    ),
    QuizQuestion(
      id: 'det_2',
      categoryId: 'detective',
      questionText:
          "Both of these are teeth found on Dutch beaches. One is from a shark, one is from a mosasaur. Which is the mosasaur tooth?",
      options: [
        "A. Left",
        "B. Right",
        "C. Both are shark teeth",
        "D. Neither, they're both modern",
      ],
      correctAnswerIndex: 1,
      explanation:
          "Mosasaur teeth are typically more cone-shaped and cylindrical, while shark teeth are flatter and triangular. Look for the rounder, more conical shape!",
      imageUrl: "https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=400",
    ),

    // Location & Timing - 2 questions
    QuizQuestion(
      id: 'loc_1',
      categoryId: 'location',
      questionText: "When is the best time to hunt for fossils on Dutch beaches?",
      options: [
        "A. During summer when it's warm",
        "B. After winter storms",
        "C. During high tide",
        "D. In the middle of the day",
      ],
      correctAnswerIndex: 1,
      explanation:
          "Winter storms wash away sand and expose fossils that were buried underneath. The best time is right after a big storm when the beach has been 'refreshed'!",
    ),
    QuizQuestion(
      id: 'loc_2',
      categoryId: 'location',
      questionText: "Where in the Netherlands are you most likely to find mosasaur fossils?",
      options: [
        "A. River beds in Amsterdam",
        "B. North Sea beaches",
        "C. Forest areas",
        "D. Mountain regions",
      ],
      correctAnswerIndex: 1,
      explanation:
          "The North Sea area was once a shallow tropical sea millions of years ago, making it the best place to find marine fossils like mosasaurs.",
    ),

    // Fossil vs Artifact - 2 questions
    QuizQuestion(
      id: 'art_1',
      categoryId: 'artifact',
      questionText: "You found a piece of worked flint on the beach. What should you do?",
      options: [
        "A. Keep it, it's just a rock",
        "B. Report it to authorities - it might be archaeological",
        "C. Throw it back",
        "D. Sell it online",
      ],
      correctAnswerIndex: 1,
      explanation:
          "In the Netherlands, archaeological artifacts like worked flint must be reported to authorities. Fossils can be kept, but artifacts belong to cultural heritage!",
    ),
    QuizQuestion(
      id: 'art_2',
      categoryId: 'artifact',
      questionText:
          "What's the legal difference between fossils and archaeological artifacts in the Netherlands?",
      options: [
        "A. No difference, same rules for both",
        "B. Fossils can be kept, artifacts must be reported",
        "C. Everything found belongs to the government",
        "D. You can keep anything you find",
      ],
      correctAnswerIndex: 1,
      explanation:
          "Fossils are considered natural findings and can be kept. Archaeological artifacts are protected cultural heritage and must be reported to prevent loss of historical knowledge.",
    ),

    // Common Confusions - 2 questions
    QuizQuestion(
      id: 'conf_1',
      categoryId: 'confusion',
      questionText:
          "Someone finds a white, smooth bone on the beach. What's the most likely explanation?",
      options: [
        "A. Dinosaur bone",
        "B. Modern animal bone (like from a bird or fish)",
        "C. Fossilized bone from prehistoric animal",
        "D. Ancient human bone",
      ],
      correctAnswerIndex: 1,
      explanation:
          "White, smooth bones are almost always modern. Fossilized bones are usually dark (brown/black) and much heavier due to mineralization over millions of years.",
    ),
    QuizQuestion(
      id: 'conf_2',
      categoryId: 'confusion',
      questionText: "You found a round, smooth black stone. Is it a fossil?",
      options: [
        "A. Yes, definitely",
        "B. Maybe, depends on other features",
        "C. No, probably just a polished pebble",
        "D. Need to test it in a lab",
      ],
      correctAnswerIndex: 2,
      explanation:
          "Many smooth black pebbles are just regular rocks polished by the sea. Look for specific features like teeth marks, bone structure, or shell patterns to identify real fossils.",
    ),

    // Anatomy & Identification - 2 questions
    QuizQuestion(
      id: 'anat_1',
      categoryId: 'anatomy',
      questionText:
          "Which part of a mosasaur skeleton is MOST commonly found on Dutch beaches?",
      options: [
        "A. Complete skull",
        "B. Teeth and vertebrae",
        "C. Complete skeletons",
        "D. Tail bones only",
      ],
      correctAnswerIndex: 1,
      explanation:
          "Teeth and vertebrae are the most common finds because they're the hardest parts of the skeleton. Complete skulls or skeletons are extremely rare!",
    ),
    QuizQuestion(
      id: 'anat_2',
      categoryId: 'anatomy',
      questionText: "Why do you find shark teeth more often than shark skeletons?",
      options: [
        "A. Sharks don't have bones, they have cartilage",
        "B. Teeth are bigger",
        "C. Skeletons dissolve in water",
        "D. People take all the skeletons",
      ],
      correctAnswerIndex: 0,
      explanation:
          "Sharks have skeletons made of cartilage, not bone. Cartilage doesn't fossilize well, but their teeth are made of hard enamel that preserves beautifully!",
    ),

    // Ecosystem Explorer - 2 questions
    QuizQuestion(
      id: 'eco_1',
      categoryId: 'ecosystem',
      questionText:
          "If you find a mosasaur fossil in the Netherlands, what does that tell you about this area millions of years ago?",
      options: [
        "A. It was a desert",
        "B. It was covered by a warm, shallow sea",
        "C. It was a tropical rainforest",
        "D. It was frozen",
      ],
      correctAnswerIndex: 1,
      explanation:
          "The Netherlands was covered by a warm, shallow tropical sea during the Cretaceous period (about 70 million years ago). That's why we find so many marine fossils!",
    ),
    QuizQuestion(
      id: 'eco_2',
      categoryId: 'ecosystem',
      questionText: "What other fossils might you find alongside a mosasaur tooth?",
      options: [
        "A. T-Rex bones",
        "B. Other marine reptiles, sharks, ancient fish",
        "C. Mammoth tusks",
        "D. Tree fossils",
      ],
      correctAnswerIndex: 1,
      explanation:
          "Mosasaurs lived in the ocean, so you'd find other marine life from the same ecosystem: plesiosaurs, ancient sharks, ammonites, and prehistoric fish.",
    ),
  ];

  static List<QuizQuestion> getQuestionsByCategory(String categoryId) {
    return questions.where((q) => q.categoryId == categoryId).toList();
  }
}
