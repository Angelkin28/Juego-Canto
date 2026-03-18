import 'package:flutter/material.dart';
import '../models/story_data.dart';

/// Widget para mostrar diálogos de historia
class StoryDialogueWidget extends StatefulWidget {
  final List<StoryDialogue> dialogues;
  final VoidCallback onComplete;

  const StoryDialogueWidget({
    super.key,
    required this.dialogues,
    required this.onComplete,
  });

  @override
  State<StoryDialogueWidget> createState() => _StoryDialogueWidgetState();
}

class _StoryDialogueWidgetState extends State<StoryDialogueWidget> {
  int currentDialogueIndex = 0;

  void _nextDialogue() {
    if (currentDialogueIndex < widget.dialogues.length - 1) {
      setState(() {
        currentDialogueIndex++;
      });
    } else {
      widget.onComplete();
    }
  }

  Color _getEmotionColor(DialogueEmotion emotion) {
    switch (emotion) {
      case DialogueEmotion.happy:
        return Colors.yellow;
      case DialogueEmotion.sad:
        return Colors.blue;
      case DialogueEmotion.angry:
      case DialogueEmotion.evil:
        return Colors.red;
      case DialogueEmotion.determined:
        return Colors.orange;
      case DialogueEmotion.nervous:
        return Colors.purple;
      case DialogueEmotion.proud:
        return Colors.amber;
      case DialogueEmotion.serious:
      case DialogueEmotion.warning:
        return Colors.deepOrange;
      case DialogueEmotion.dramatic:
        return Colors.redAccent;
      case DialogueEmotion.awed:
        return Colors.cyan;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogue = widget.dialogues[currentDialogueIndex];
    final emotionColor = _getEmotionColor(dialogue.emotion);

    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          margin: const EdgeInsets.all(40),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: emotionColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: emotionColor.withValues(alpha: 0.5),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Speaker name
                Text(
                  dialogue.speaker,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: emotionColor,
                  ),
                ),
                const SizedBox(height: 16),
          
                // Dialogue text
                Text(
                  dialogue.text,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
          
                // Continue button
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _nextDialogue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emotionColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: Text(
                      currentDialogueIndex < widget.dialogues.length - 1
                          ? 'Siguiente'
                          : '¡Continuar!',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
          
                // Progress indicator
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (currentDialogueIndex + 1) / widget.dialogues.length,
                  backgroundColor: Colors.grey[800],
                  valueColor: AlwaysStoppedAnimation<Color>(emotionColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget para mostrar mensajes de ánimo
class EncouragementMessage extends StatelessWidget {
  final String message;

  const EncouragementMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.5),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
