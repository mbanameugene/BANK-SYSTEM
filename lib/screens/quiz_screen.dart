import 'package:flutter/material.dart';
import '../models/question.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  bool _completed = false;

  final List<Question> _bankingQuestions = [
    Question(
      questionText: "What does liquidity represent inside a commercial bank ecosystem?",
      options: ["Total structural vault concrete strength", "How effortlessly assets can transfer into ready cash", "The corporate branding color scheme", "The volume of online users online simultaneously"],
      correctAnswerIndex: 1,
    ),
    Question(
      questionText: "Which instrument carries fixed maturity returns alongside principal protections?",
      options: ["High-Volatility Growth Stocks", "Cryptocurrency Trading Accounts", "Certificate of Deposit (CD)", "Standard Credit Cards"],
      correctAnswerIndex: 2,
    ),
    Question(
      questionText: "What does compiling compound interest achieve over standard simple parameters?",
      options: ["Accumulates gains strictly on the base principal baseline", "Accrues structural gains over principal values plus accumulated historical interests", "Halves total payout distributions", "Eliminates regular maintenance processing parameters"],
      correctAnswerIndex: 1,
    ),
  ];

  void _processAnswer(int selectedOptionIndex) {
    if (selectedOptionIndex == _bankingQuestions[_currentIndex].correctAnswerIndex) {
      _score++;
    }
    setState(() {
      if (_currentIndex + 1 < _bankingQuestions.length) {
        _currentIndex++;
      } else {
        _completed = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Financial Intelligence Quiz")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _completed
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.emoji_events, size: 90, color: Colors.amber),
                  const SizedBox(height: 16),
                  const Text("Challenge Terminated!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text("Final Score Metrics: $_score / ${_bankingQuestions.length}", style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3C72), foregroundColor: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Return to Home Base"),
                  )
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Question Index Progress: ${_currentIndex + 1}/${_bankingQuestions.length}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(_bankingQuestions[_currentIndex].questionText, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E3C72))),
                  const SizedBox(height: 32),
                  ...List.generate(
                    _bankingQuestions[_currentIndex].options.length,
                    (idx) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        ),
                        onPressed: () => _processAnswer(idx),
                        child: Text(_bankingQuestions[_currentIndex].options[idx], style: const TextStyle(fontSize: 15)),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}