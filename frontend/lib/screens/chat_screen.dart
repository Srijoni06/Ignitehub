import 'package:flutter/material.dart';
import '../logic/motion_sensor_analyzer.dart';
import '../widgets/avatar_widget.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  late MotionSensorAnalyzer sensorAnalyzer;

  String aiReply = "Hi, I’m here with you 💜\nYou can say anything.";

  @override
  void initState() {
    super.initState();

    // 📱 Start body motion sensor
    sensorAnalyzer = MotionSensorAnalyzer();

    sensorAnalyzer.onStateChanged = (state) {
      print("BODY STATE: $state");

      if (state == "dysregulated") {
        setState(() {
          aiReply =
              "I feel your body needs support 💜 Want to try a calming activity?";
        });
      }
    };
  }

  void sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      aiReply =
          "I hear you 🌈\nWould you like to try something calming or playful together?";
    });

    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Caregiver"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const AICaregiverAvatar(),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(aiReply, textAlign: TextAlign.center),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Say anything… 💭",
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendMessage,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
