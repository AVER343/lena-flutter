import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/message.dart';
import '../controllers/chat_providers.dart';
import 'package:flutter_lena/core/widgets/app_input.dart';
import 'package:flutter_lena/core/widgets/glass_container.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;

  const ChatScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isRecording = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _controller.text.trim();
    if (content.isEmpty) return;

    ref
        .read(chatMessagesProvider(widget.conversationId).notifier)
        .sendMessage(content);
    _controller.clear();

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });
    // TODO: Implement actual voice recording logic
    if (_isRecording) {
      // Simulate listening
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _isRecording) {
          setState(() {
            _controller.text = "Hello LENA, how are you?";
            _isRecording = false;
          });
        }
      });
    }
  }

  void _analyzeChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chat Analysis'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Summary: This conversation is about...'),
            SizedBox(height: 8),
            Text('Tags: #coding #flutter'),
            SizedBox(height: 8),
            Text('Memories: User creates Flutter apps.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(
      chatMessagesProvider(widget.conversationId),
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: GlassContainer(
          borderRadius: BorderRadius.zero,
          opacity: 0.1,
          blur: 10,
          child: Container(),
        ),
        title: Text(
          'Chat',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/welcome'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'Analyze Chat',
            onPressed: _analyzeChat,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.surface,
                    colorScheme.surface,
                    colorScheme.primary.withOpacity(0.05),
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              Expanded(
                child: messagesAsync.when(
                  data: (messages) {
                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          'Start a conversation...',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isUser = message.role == MessageRole.user;
                        return Align(
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            constraints: const BoxConstraints(maxWidth: 600),
                            child: GlassContainer(
                              color: isUser
                                  ? colorScheme.primary
                                  : colorScheme.surface,
                              opacity: isUser ? 0.9 : 0.5,
                              padding: const EdgeInsets.all(16),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: isUser
                                    ? const Radius.circular(16)
                                    : Radius.zero,
                                bottomRight: isUser
                                    ? Radius.zero
                                    : const Radius.circular(16),
                              ),
                              child: Text(
                                message.content,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isUser
                                      ? colorScheme.onPrimary
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error: $err')),
                ),
              ),

              // Input Area
              GlassContainer(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                opacity: 0.8,
                padding: const EdgeInsets.all(16),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _toggleRecording,
                        icon: Icon(
                          _isRecording ? Icons.mic : Icons.mic_none,
                          color: _isRecording
                              ? Colors.redAccent
                              : colorScheme.onSurfaceVariant,
                        ),
                        tooltip: 'Voice Input',
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _isRecording
                            ? const Center(
                                child: Text(
                                  'Listening...',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              )
                            : AppInput(
                                label: '', // No label for chat input
                                placeholder: 'Type a message...',
                                controller: _controller,
                                onSubmitted: (_) => _sendMessage(),
                              ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: _sendMessage,
                        style: IconButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          padding: const EdgeInsets.all(12),
                        ),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
