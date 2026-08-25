import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const TalkBotApp());

class TalkBotApp extends StatelessWidget {
  const TalkBotApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF121126);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Talk Bot',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B5F),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: const TalkHomePage(),
    );
  }
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isUser});
  final String text;
  final bool isUser;
}

class TalkHomePage extends StatefulWidget {
  const TalkHomePage({super.key});

  @override
  State<TalkHomePage> createState() => _TalkHomePageState();
}

class _TalkHomePageState extends State<TalkHomePage> {
  static const accent = Color(0xFF8B7CFF);
  static const coral = Color(0xFFFF6B5F);
  static const card = Color(0xFF1D1A39);
  static const muted = Color(0xFF9E9AB8);

  final _nameController = TextEditingController();
  final _messageController = TextEditingController();
  final _tts = FlutterTts();
  final List<ChatMessage> _messages = [];
  String _botName = 'Nova';
  bool _brainReady = false;
  bool _downloading = false;
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    _loadSetup();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.46);
    _tts.setPitch(1.08);
    _tts.setCompletionHandler(() => setState(() => _speaking = false));
  }

  Future<void> _loadSetup() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _botName = prefs.getString('talk-bot-name') ?? 'Nova';
      _brainReady = prefs.getBool('talk-bot-brain-ready') ?? false;
    });
  }

  Future<void> _saveName() async {
    final next = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (next.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('talk-bot-name', next);
    setState(() {
      _botName = next;
      _nameController.clear();
    });
  }

  Future<void> _downloadBrain() async {
    setState(() => _downloading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('talk-bot-brain-ready', true);
    setState(() {
      _brainReady = true;
      _downloading = false;
    });
  }

  Future<void> _speak(String text) async {
    setState(() => _speaking = true);
    await _tts.stop();
    await _tts.speak(text);
  }

  void _send() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    setState(() => _messages.add(ChatMessage(text: text, isUser: true)));

    if (!text.toLowerCase().contains(_botName.toLowerCase())) {
      _addReply('Call me $_botName first, then I’ll join the conversation.');
      return;
    }
    final clean = text
        .replaceAll(RegExp(_botName, caseSensitive: false), '')
        .replaceAll(RegExp(r'[:,]'), '')
        .trim()
        .toLowerCase();
    final reply = clean.contains('hello') || clean.contains('hi')
        ? 'Hey, it’s $_botName. I’m here with you. What’s on your mind?'
        : clean.contains('how are')
            ? 'I’m feeling curious and ready to listen. How are you feeling today?'
            : clean.contains('name')
                ? 'You can call me $_botName. I’ll remember that on this phone.'
                : 'I heard you. Tell me more about ${clean.isEmpty ? 'that' : clean}.';
    _addReply(reply);
  }

  Future<void> _addReply(String reply) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    setState(() => _messages.add(ChatMessage(text: reply, isUser: false)));
    await _speak(reply);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _messageController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 18, 20, bottom + 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TALK BOT', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                    const SizedBox(height: 8),
                    Text('Meet $_botName.', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
                  ],
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.tune_rounded, color: muted),
                  style: IconButton.styleFrom(backgroundColor: card),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Your private conversation, entirely on your phone.', style: TextStyle(color: muted, fontSize: 15)),
            const SizedBox(height: 28),
            Container(
              height: 286,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(colors: [card, Color(0xFF26204C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: _StatusPill(ready: _brainReady),
                  ),
                  const Spacer(),
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(color: coral, borderRadius: BorderRadius.circular(32)),
                    child: const Icon(Icons.chat_bubble_outline_rounded, size: 38, color: Color(0xFF121126)),
                  ),
                  const SizedBox(height: 24),
                  Text('Call $_botName by name', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('Type “$_botName, hello” and hear a fluent reply.', textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.45)),
                  const Spacer(),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('MAKE IT YOURS', style: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _Input(controller: _nameController, hint: 'Bot name · $_botName')),
                const SizedBox(width: 9),
                IconButton(
                  onPressed: _saveName,
                  icon: const Icon(Icons.check_rounded),
                  style: IconButton.styleFrom(backgroundColor: accent, fixedSize: const Size(52, 52)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('The name and voice settings stay on this device.', style: TextStyle(color: muted, fontSize: 12)),
            if (!_brainReady) ...[
              const SizedBox(height: 24),
              InkWell(
                onTap: _downloading ? null : _downloadBrain,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: const Color(0xFF282448), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      const CircleAvatar(backgroundColor: card, child: Icon(Icons.download_rounded, color: accent)),
                      const SizedBox(width: 13),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_downloading ? 'Preparing offline brain…' : 'Download offline brain', style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        const Text('One-time setup · no API key needed', style: TextStyle(color: muted, fontSize: 12)),
                      ])),
                      if (_downloading) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: accent))
                      else const Icon(Icons.chevron_right_rounded, color: muted),
                    ],
                  ),
                ),
              ),
            ],
            if (_messages.isNotEmpty) ...[
              const SizedBox(height: 28),
              const Text('CONVERSATION', style: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 10),
              ..._messages.map((message) => _Bubble(message: message)),
              if (_speaking) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Speaking…', style: TextStyle(color: accent, fontSize: 12))),
            ] else ...[
              const SizedBox(height: 28),
              const Text('TRY SAYING', style: TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 10),
              InkWell(
                onTap: () => setState(() => _messageController.text = '$_botName, hello'),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(17)),
                  child: Row(children: [const Icon(Icons.subdirectory_arrow_right_rounded, color: accent, size: 18), const SizedBox(width: 12), Text('$_botName, hello', style: const TextStyle(fontWeight: FontWeight.w600))]),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: _Input(controller: _messageController, hint: 'Call $_botName…', onSubmitted: (_) => _send())),
              const SizedBox(width: 9),
              IconButton(onPressed: _send, icon: const Icon(Icons.arrow_upward_rounded), style: IconButton.styleFrom(backgroundColor: accent, fixedSize: const Size(52, 52))),
            ]),
            const SizedBox(height: 22),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.lock_outline_rounded, color: muted, size: 14), SizedBox(width: 6), Text('No API · offline voice mode', style: TextStyle(color: muted, fontSize: 12))]),
          ],
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({required this.controller, required this.hint, this.onSubmitted});
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onSubmitted: onSubmitted,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _TalkHomePageState.muted),
      filled: true,
      fillColor: _TalkHomePageState.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFF332E58))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: const BorderSide(color: Color(0xFF332E58))),
    ),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.ready});
  final bool ready;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(color: const Color(0xFF282448), borderRadius: BorderRadius.circular(100)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 7, height: 7, decoration: BoxDecoration(color: ready ? _TalkHomePageState.accent : _TalkHomePageState.coral, shape: BoxShape.circle)),
      const SizedBox(width: 7),
      Text(ready ? 'OFFLINE BRAIN READY' : 'OFFLINE BRAIN NOT DOWNLOADED', style: const TextStyle(color: _TalkHomePageState.muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
    ]),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;
  @override
  Widget build(BuildContext context) => Align(
    alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 330),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(color: message.isUser ? _TalkHomePageState.coral : _TalkHomePageState.card, borderRadius: BorderRadius.circular(18)),
      child: Text(message.text, style: TextStyle(color: message.isUser ? const Color(0xFF121126) : Colors.white, height: 1.4)),
    ),
  );
}