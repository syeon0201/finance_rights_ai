// lib/screens/chat_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final String? userId;
  final bool hasMyData;

  const ChatScreen({
    super.key,
    this.userId,
    this.hasMyData = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    _messages.addAll([
      ChatMessage(
        text: "안녕하세요! 금융권리보호 AI 상담사입니다. 무엇을 도와드릴까요?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
      ChatMessage(
        text: widget.hasMyData
            ? "마이데이터가 연결되어 있어 더욱 정확한 상담을 제공해드릴 수 있습니다."
            : "마이데이터를 연결하시면 개인화된 상담을 받으실 수 있습니다.",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ]);
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(
        text: message,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    _messageController.clear();
    _jumpToTopSafely();

    try {
      final response = await ApiService.queryChatbot(
        query: message,
        userId: widget.userId,
        includeMyData: widget.hasMyData,
      );

      // 백엔드 응답 키에 맞춰 결과 추출
      final resultText = (response['result'] ??
              response['answer'] ??
              response['message'] ??
              response.toString())
          .toString();

      final personalized =
          (response['personalized'] ?? response['is_personalized'] ?? false)
              as bool;

      setState(() {
        _messages.add(ChatMessage(
          text: resultText,
          isUser: false,
          timestamp: DateTime.now(),
          isPersonalized: personalized,
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: "죄송합니다. 오류가 발생했습니다.\n원인: $e",
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }

    _jumpToTopSafely();
  }

  void _jumpToTopSafely() {
    // reverse:true 이므로 리스트 맨 위(=offset 0)가 최신 위치
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appBarActions = <Widget>[
      if (widget.hasMyData)
        const Icon(Icons.link, color: Colors.green)
      else
        IconButton(
          icon: const Icon(Icons.link_off),
          onPressed: () => Navigator.pushNamed(context, '/mydata-connect'),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('금융권리보호 상담'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: appBarActions,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return ChatMessageWidget(message: message);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 16),
                  Text('답변을 생성하고 있습니다...'),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: '질문을 입력하세요...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  icon: const Icon(Icons.send),
                  color: Colors.blue[600],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isPersonalized;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isPersonalized = false,
  });
}

class ChatMessageWidget extends StatelessWidget {
  final ChatMessage message;

  const ChatMessageWidget({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              backgroundColor: Colors.blue[600],
              child: const Icon(Icons.smart_toy, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser ? Colors.blue[600] : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    message.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black,
                    ),
                  ),
                  if (message.isPersonalized)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '개인화된 답변',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.person, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }
}