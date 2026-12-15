import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  static const Color bunny = Color(0xFFFFE7FF);
  static const Color green = Color(0xFFB2F9E7);
  static const Color lemon = Color(0xFFFFFABF);
  static const Color lilac = Color(0xFFBFC4FF);
  static const Color pink = Color(0xFFF4ADCF);
  static const Color dark = Color(0xFF454052);

  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _questionController = TextEditingController();
  final _imageController = TextEditingController();

  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  String selectedType = 'multiple_choice';
  int correctIndex = 0;
  bool isLoading = false;

  Future<void> saveQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedType == 'multiple_choice' &&
        _optionControllers.any((controller) => controller.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all answer options.')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final options = selectedType == 'multiple_choice'
          ? _optionControllers
              .map((controller) => controller.text.trim())
              .toList()
          : null;

      await context.read<GameProvider>().createQuestionOnline(
        topic: _topicController.text.trim(),
        type: selectedType,
        text: _questionController.text.trim(),
        options: options,
        correctIndex:
            selectedType == 'multiple_choice' ? correctIndex : null,
        imageUrl: _imageController.text.trim().isEmpty
            ? null
            : _imageController.text.trim(),
      );

      if (!mounted) return;

      _topicController.clear();
      _questionController.clear();
      _imageController.clear();

      for (final controller in _optionControllers) {
        controller.clear();
      }

      setState(() {
        correctIndex = 0;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question saved successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save question: $e')),
      );
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    _questionController.dispose();
    _imageController.dispose();

    for (final controller in _optionControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bunny,
      appBar: AppBar(
        title: const Text(
          'Question Bank',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: bunny,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Icon(
                          Icons.library_books_rounded,
                          size: 60,
                          color: dark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Create New Question',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'Add questions to your classroom quiz.',
                          style: TextStyle(color: dark),
                        ),
                      ),
                      const SizedBox(height: 28),

                      _sectionTitle('Question Topic'),
                      _textField(
                        controller: _topicController,
                        hint: 'Enter topic (e.g. Mathematics)',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Please enter a topic'
                                : null,
                      ),

                      const SizedBox(height: 20),

                      _sectionTitle('Question Type'),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: lilac,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedType,
                            isExpanded: true,
                            dropdownColor: lilac,
                            style: const TextStyle(
                              color: dark,
                              fontSize: 15,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'multiple_choice',
                                child: Text('Multiple Choice'),
                              ),
                              DropdownMenuItem(
                                value: 'true_false',
                                child: Text('True / False'),
                              ),
                              DropdownMenuItem(
                                value: 'short_answer',
                                child: Text('Short Answer'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                selectedType = value;
                                correctIndex = 0;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      _sectionTitle('Question'),
                      _textField(
                        controller: _questionController,
                        hint: 'Write your question here...',
                        maxLines: 4,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Please enter a question'
                                : null,
                      ),

                      const SizedBox(height: 20),

                      if (selectedType == 'multiple_choice') ...[
                        _sectionTitle('Answer Options'),
                        const Text(
                          'Select the circle next to the correct answer.',
                          style: TextStyle(color: dark, fontSize: 12),
                        ),
                        const SizedBox(height: 12),

                        ...List.generate(4, (index) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: index.isEven ? green : pink,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Radio<int>(
                                  value: index,
                                  groupValue: correctIndex,
                                  activeColor: dark,
                                  onChanged: (value) {
                                    setState(() {
                                      correctIndex = value!;
                                    });
                                  },
                                ),
                                Expanded(
                                  child: TextFormField(
                                    controller: _optionControllers[index],
                                    decoration: InputDecoration(
                                      hintText: 'Option ${index + 1}',
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],

                      if (selectedType == 'true_false') ...[
                        _sectionTitle('Correct Answer'),
                        Container(
                          decoration: BoxDecoration(
                            color: green,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: RadioListTile<bool>(
                            title: const Text('True'),
                            value: true,
                            groupValue: correctIndex == 0,
                            onChanged: (_) {
                              setState(() => correctIndex = 0);
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: pink,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: RadioListTile<bool>(
                            title: const Text('False'),
                            value: false,
                            groupValue: correctIndex == 1,
                            onChanged: (_) {
                              setState(() => correctIndex = 1);
                            },
                          ),
                        ),
                      ],

                      if (selectedType == 'short_answer') ...[
                        _sectionTitle('Correct Answer'),
                        const Text(
                          'The correct answer can be evaluated by the teacher.',
                          style: TextStyle(color: dark, fontSize: 13),
                        ),
                      ],

                      const SizedBox(height: 20),

                      _sectionTitle('Image URL (Optional)'),
                      _textField(
                        controller: _imageController,
                        hint: 'Paste an image URL',
                        requiredField: false,
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: isLoading ? null : saveQuestion,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_rounded),
                          label: Text(
                            isLoading ? 'Saving...' : 'Save Question',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: dark,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: TextButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Back to Dashboard'),
                          style: TextButton.styleFrom(
                            foregroundColor: dark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: dark,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
    bool requiredField = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: requiredField ? validator : null,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}