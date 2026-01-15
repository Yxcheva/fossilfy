import 'package:flutter/material.dart';
import 'scan_progress.dart';
import 'analysis_screen.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  int _questionIndex = 0;
  final Map<String, String> _userAnswers = {};
  final Map<int, TextEditingController> _textControllers = {};

  final List<Map<String, dynamic>> _questions = [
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
  }

  void _handleCustomAnswer(int questionIndex) {
    final controller = _textControllers[questionIndex];
    if (controller != null && controller.text.isNotEmpty) {
      setState(() {
        _userAnswers[_questions[questionIndex]['question']] = controller.text;
        _questionIndex++;
      });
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
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(data['question']),
                    ),
                    if (data['isMap'] == true)
                      Container(
                        height: 150,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.grey[300],
                        alignment: Alignment.center,
                        child: const Text("Map Placeholder"),
                      ),
                    if (index == _questionIndex) ...[
                      ...data['answers'].map<Widget>((answer) {
                        return Padding(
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
                        );
                      }).toList(),
                      const SizedBox(height: 10),
                      const Text(
                        'Or type your own answer:',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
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
                                hintText: 'Type here...',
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
                    if (index < _questionIndex)
                      Align(
                        alignment: Alignment.centerRight,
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
