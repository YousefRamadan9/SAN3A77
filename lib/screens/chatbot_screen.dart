import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text: 'أهلاً! أنا المساعد الذكي لصنعة. اسألني عن الحجز أو الخدمات أو الأسعار.',
      isUser: false,
    ),
  ];

  final List<String> _quickPrompts = const [
    'كيف أحجز خدمة؟',
    'ما الخدمات المتاحة؟',
    'كم تكلفة الزيارة؟',
    'هل يوجد طوارئ؟',
  ];

  List<_ReplyAction> _replyActions = const [];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _resetChat() {
    setState(() {
      _messages
        ..clear()
        ..add(
          const _ChatMessage(
            text: 'أهلاً! أنا المساعد الذكي لصنعة. اسألني عن الحجز أو الخدمات أو الأسعار.',
            isUser: false,
          ),
        );
      _replyActions = const [];
    });
    _scrollToBottom();
  }

  void _sendPrompt(String text) {
    final value = text.trim();
    if (value.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: value, isUser: true));
      _controller.clear();
      _replyActions = const [];
    });

    _scrollToBottom();

    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (!mounted) return;

      final response = _buildReply(value);
      setState(() {
        _messages.add(_ChatMessage(text: response.text, isUser: false));
        _replyActions = response.actions;
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  _ChatResponse _buildReply(String input) {
    final text = _normalize(input);

    if (_matches(text, ['مرحبا', 'اهلا', 'سلام', 'هاي'])) {
      return const _ChatResponse(
        text: 'أهلاً بيك! أقدر أساعدك في اختيار الخدمة المناسبة أو شرح طريقة الحجز.',
        actions: [
          _ReplyAction(label: 'الخدمات', query: 'ما الخدمات المتاحة؟'),
          _ReplyAction(label: 'الحجز', query: 'كيف أحجز خدمة؟'),
        ],
      );
    }

    if (_matches(text, ['كيف احجز', 'احجز', 'حجز', 'موعد'])) {
      return const _ChatResponse(
        text: 'تقدر تحجز من أي خدمة داخل الصفحة الرئيسية، وبعدها نكمل معاك تفاصيل الموعد والعنوان.',
        actions: [
          _ReplyAction(label: 'سباكة', query: 'أحتاج سباكة'),
          _ReplyAction(label: 'كهرباء', query: 'أحتاج كهرباء'),
          _ReplyAction(label: 'نظافة', query: 'أحتاج نظافة'),
        ],
      );
    }

    if (_matches(text, ['خدمه', 'خدمات', 'المتاح', 'متاح'])) {
      return const _ChatResponse(
        text: 'الخدمات المتاحة هي: سباكة، كهرباء، نظافة، نجارة، نقاشة، وتكييف.',
        actions: [
          _ReplyAction(label: 'سباكة', query: 'أحتاج سباكة'),
          _ReplyAction(label: 'كهرباء', query: 'أحتاج كهرباء'),
          _ReplyAction(label: 'تكييف', query: 'أحتاج تكييف'),
        ],
      );
    }

    if (_matches(text, ['سعر', 'تكلفه', 'اسعار', 'اسعارنا'])) {
      return const _ChatResponse(
        text: 'الأسعار بتختلف حسب نوع الخدمة والموقع والتفاصيل. لو تحب، أقدر أوجهك للخدمة المناسبة أولاً.',
        actions: [
          _ReplyAction(label: 'الخدمات', query: 'ما الخدمات المتاحة؟'),
          _ReplyAction(label: 'طريقة الحجز', query: 'كيف أحجز خدمة؟'),
        ],
      );
    }

    if (_matches(text, ['طوارئ', 'عاجل', 'مستعجل', 'سرعه'])) {
      return const _ChatResponse(
        text: 'لو الحالة عاجلة، اكتب نوع المشكلة وأنا أوجهك لأسرع خدمة مناسبة داخل التطبيق.',
        actions: [
          _ReplyAction(label: 'تسريب مياه', query: 'عندي تسريب مياه'),
          _ReplyAction(label: 'عطل كهرباء', query: 'عندي عطل كهرباء'),
        ],
      );
    }

    if (_matches(text, ['عنوان', 'موقع', 'فين', 'اين', 'مكان'])) {
      return const _ChatResponse(
        text: 'اختيار العنوان يتم أثناء الحجز، ولو تحب أشرح لك الخطوات كاملة أنا جاهز.',
        actions: [
          _ReplyAction(label: 'خطوات الحجز', query: 'كيف أحجز خدمة؟'),
        ],
      );
    }

    if (_matches(text, ['سباكه', 'مواسير', 'تسريب', 'حنفيه'])) {
      return const _ChatResponse(
        text: 'واضح إنك تحتاج سباكة. هذه الخدمة مناسبة لتسريب المياه، المواسير، والحنفيات.',
        actions: [
          _ReplyAction(label: 'احجز سباكة', query: 'كيف أحجز سباكة؟'),
        ],
      );
    }

    if (_matches(text, ['كهرباء', 'سلك', 'فيوز', 'انقطاع', 'لمبه'])) {
      return const _ChatResponse(
        text: 'واضح إن الموضوع كهرباء. أقدر أوجّهك لخدمة الكهرباء داخل التطبيق بسرعة.',
        actions: [
          _ReplyAction(label: 'احجز كهرباء', query: 'كيف أحجز كهرباء؟'),
        ],
      );
    }

    if (_matches(text, ['تنظيف', 'نظافه', 'غسيل', 'ترتيب'])) {
      return const _ChatResponse(
        text: 'لو المطلوب تنظيف، نقدر نبدأ بخدمة النظافة ونحدد نوع المكان أو المساحة أثناء الحجز.',
        actions: [
          _ReplyAction(label: 'احجز نظافة', query: 'كيف أحجز نظافة؟'),
        ],
      );
    }

    return const _ChatResponse(
      text: 'ممكن أوضح لك الحجز، الخدمات المتاحة، أو أساعدك تختار القسم المناسب لمشكلتك.',
      actions: [
        _ReplyAction(label: 'الخدمات', query: 'ما الخدمات المتاحة؟'),
        _ReplyAction(label: 'الحجز', query: 'كيف أحجز خدمة؟'),
      ],
    );
  }

  bool _matches(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }

  String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المساعد الذكي'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'إعادة المحادثة',
            onPressed: _resetChat,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مساعد صنعة الذكي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'اسأل عن الحجز، الخدمات، أو أي استفسار سريع.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final prompt = _quickPrompts[index];
                return ActionChip(
                  label: Text(prompt),
                  onPressed: () => _sendPrompt(prompt),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _quickPrompts.length,
            ),
          ),
          if (_replyActions.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final action = _replyActions[index];
                  return FilledButton.tonal(
                    onPressed: () => _sendPrompt(action.query),
                    child: Text(action.label),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _replyActions.length,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _MessageBubble(message: message);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _sendPrompt,
                    decoration: InputDecoration(
                      hintText: 'اكتب سؤالك هنا...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => _sendPrompt(_controller.text),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final align = message.isUser ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor = message.isUser ? const Color(0xFF1565C0) : Colors.white;
    final textColor = message.isUser ? Colors.white : const Color(0xFF1F2937);

    return Align(
      alignment: align,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(message.isUser ? 18 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 18),
          ),
          border: message.isUser ? null : Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({
    required this.text,
    required this.isUser,
  });
}

class _ReplyAction {
  final String label;
  final String query;

  const _ReplyAction({
    required this.label,
    required this.query,
  });
}

class _ChatResponse {
  final String text;
  final List<_ReplyAction> actions;

  const _ChatResponse({
    required this.text,
    required this.actions,
  });
}
