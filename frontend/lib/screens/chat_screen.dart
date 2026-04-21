import 'package:flutter/material.dart';
import '../widgets/avatar_widget.dart';
import '../logic/regulation_monitor.dart'; // ✅ use THIS

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final RegulationMonitor monitor = RegulationMonitor(); // ✅ correct system

  String aiReply = "Hi, I’m here with you 💜\nYou can say anything.";
  String bodyState = "regulated";

  @override
  void initState() {
    super.initState();

    // 🧠 Listen for body regulation changes
    monitor.onStateChanged = (state) {
      print("BODY STATE: $state");

      setState(() {
        bodyState = state;
      });

      if (state == "dysregulated") {
        setState(() {
          aiReply =
              "I feel your body needs support 💜 Want to try a calming activity?";
        });
      }
    };

    monitor.startMonitoring(); // 🔥 YOU FORGOT THIS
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
    monitor.stopMonitoring(); // ✅ stop sensors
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

          /// 🤖 Animated Avatar
          const AICaregiverAvatar(),

          const SizedBox(height: 20),

          /// 🧠 Body Regulation Status
          Text(
            "Body State: $bodyState",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          /// 💬 AI Message Bubble
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              aiReply,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),

          const Spacer(),

          /// ⌨️ Input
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
