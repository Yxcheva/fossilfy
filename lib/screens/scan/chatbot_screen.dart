import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'scan_progress.dart';
import 'analysis_screen.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> with SingleTickerProviderStateMixin {
  int _questionIndex = 0;
  final Map<String, String> _userAnswers = {};
  final Map<int, TextEditingController> _textControllers = {};
  bool _isTyping = false;
  bool _showQuestion = false;

  // Reference image URL
  static const String _referenceImageUrl = 
    'https://firebasestorage.googleapis.com/v0/b/fossilfy-adf61.firebasestorage.app/o/reference_images%2Fclose-up-of-eindhoven-netherlands-map-with-red-pin-travel-concept-GDAW1E.jpg?alt=media&token=7b7c105f-7603-415a-9570-8c303a244377';

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What do you think this fossil is? (Enter your best guess)',
      'answers': [],
      'requiresText': true,
    },
    {
      'question': 'What is the shape of the object?',
      'answers': ['Triangular/Pointed', 'Rounded/Oval', 'Long/Thin', 'Irregular/No Shape'],
    },
    {
      'question': 'What does this texture feel like?',
      'answers': ['Smooth', 'Grooved/Ridged', 'Porous/Spongy', 'Other'],
    },
    {
      'question': 'What is the colour of the object?',
      'answers': ['Black/Dark Grey', 'Brown', 'Beige/Light grey', 'White', 'Mixed Colours'],
    },
    {
      'question': 'Is this where you found this fossil? Click the map to correct it.',
      'answers': ['The map is correct'],
      'isMap': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _showQuestionWithDelay();
  }

  void _showQuestionWithDelay() {
    setState(() {
      _isTyping = true;
      _showQuestion = false;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _showQuestion = true;
        });
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleAnswer(int questionIndex, String answer) {
    setState(() {
      _userAnswers[_questions[questionIndex]['question']] = answer;
      _questionIndex++;
    });

    if (_questionIndex < _questions.length) {
      _showQuestionWithDelay();
    }
  }

  void _handleCustomAnswer(int questionIndex) {
    final controller = _textControllers[questionIndex];
    if (controller != null && controller.text.isNotEmpty) {
      setState(() {
        _userAnswers[_questions[questionIndex]['question']] = controller.text;
        _questionIndex++;
      });

      if (_questionIndex < _questions.length) {
        _showQuestionWithDelay();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat Bot", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const ScanProgress(currentStep: 3),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _questionIndex + 1,
              itemBuilder: (context, index) {
                if (index >= _questions.length) return const SizedBox.shrink();
                final data = _questions[index];
                final isCurrentQuestion = index == _questionIndex;
                final requiresText = data['requiresText'] == true;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedOpacity(
                      opacity: index <= _questionIndex ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: AnimatedSlide(
                        offset: index <= _questionIndex ? Offset.zero : const Offset(-0.3, 0),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(data['question']),
                        ),
                      ),
                    ),

                    if (isCurrentQuestion && _isTyping)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _TypingIndicator(),
                          ],
                        ),
                      ),

                    if (data['isMap'] == true && isCurrentQuestion && _showQuestion)
                      AnimatedOpacity(
                        opacity: _showQuestion ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 400),
                        child: Container(
                          height: 200,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[400]!),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.network(
                            _referenceImageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: const Color(0xFF6CC26D),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.map, size: 50, color: Colors.grey[400]),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Map Placeholder',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                    if (isCurrentQuestion && _showQuestion && !requiresText) ...[
                      ...data['answers'].map<Widget>((answer) {
                        return AnimatedOpacity(
                          opacity: _showQuestion ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 400),
                          child: AnimatedSlide(
                            offset: _showQuestion ? Offset.zero : const Offset(0.3, 0),
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOut,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: const BorderSide(color: Colors.grey),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () => _handleAnswer(index, answer),
                                child: Text(answer),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                      if (data['answers'].isNotEmpty) const SizedBox(height: 10),
                    ],

                    if (isCurrentQuestion && _showQuestion)
                      AnimatedOpacity(
                        opacity: _showQuestion ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 400),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              requiresText ? 'Type your answer:' : 'Or type your own answer:',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _textControllers.putIfAbsent(
                                      index,
                                      () => TextEditingController(),
                                    ),
                                    decoration: InputDecoration(
                                      hintText: requiresText ? 'Enter fossil name...' : 'Type here...',
                                      filled: true,
                                      fillColor: Colors.grey[100],
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    textCapitalization: TextCapitalization.words,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => _handleCustomAnswer(index),
                                  icon: const Icon(Icons.send),
                                  color: const Color(0xFF6CC26D),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                    if (index < _questionIndex)
                      Align(
                        alignment: Alignment.centerRight,
                        child: AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: AnimatedSlide(
                            offset: Offset.zero,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOut,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              decoration: const BoxDecoration(
                                color: Color(0xFFDCF8C6),
                                borderRadius: BorderRadius.all(Radius.circular(20)),
                              ),
                              child: Text(_userAnswers[data['question']] ?? ''),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _questionIndex == _questions.length
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF6CC26D),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AnalysisScreen(userAnswers: _userAnswers),
                ),
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white),
            )
          : null,
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final delay = index * 0.2;
            final value = (_controller.value - delay) % 1.0;
            final opacity = (math.sin(value * math.pi * 2) + 1) / 2;
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3 + (opacity * 0.7)),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
