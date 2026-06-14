import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../models/message_model.dart';
import '../../../core/services/gemini_service.dart';

// ── Chat State ─────────────────────────────────────────────────────────
class ChatState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final bool isLoadingHistory;
  final String? errorMessage;

  const ChatState({
    this.messages = const [],
    this.isTyping = false,
    this.isLoadingHistory = false,
    this.errorMessage,
  });

  bool get isEmpty => messages.isEmpty;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    bool? isLoadingHistory,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

// ── Chat Notifier ──────────────────────────────────────────────────────
class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(const ChatState(isLoadingHistory: true)) {
    _loadHistory();
  }

  // ── Load persisted chat history from SQLite ──────────────────────
  Future<void> _loadHistory() async {
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query(
        'chat_messages',
        orderBy: 'id ASC',
        limit: 200,
      );

      final loaded = rows.map((row) => ChatMessage(
        content: row['content'] as String,
        role: (row['role'] as String) == 'user' ? MessageRole.user : MessageRole.ai,
        isError: (row['is_error'] as int) == 1,
        timestamp: DateTime.tryParse(row['timestamp'] as String) ?? DateTime.now(),
      )).toList();

      if (loaded.isEmpty) {
        // First launch — show welcome, don't save it
        state = state.copyWith(
          messages: [_welcomeMessage()],
          isLoadingHistory: false,
        );
      } else {
        state = state.copyWith(messages: loaded, isLoadingHistory: false);
      }
    } catch (_) {
      state = state.copyWith(
        messages: [_welcomeMessage()],
        isLoadingHistory: false,
      );
    }
  }

  ChatMessage _welcomeMessage() => ChatMessage(
    content: kChatWelcomeMessage,
    role: MessageRole.ai,
  );

  // ── Send a message ───────────────────────────────────────────────
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(content: text.trim(), role: MessageRole.user);

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isTyping: true,
      clearError: true,
    );

    await _persist(userMsg);

    try {
      final history = state.messages
          .where((m) => m.content != kChatWelcomeMessage)
          .map((m) => m.toHistoryMap())
          .toList();

      final reply = await GeminiService.chat(
        userMessage: text.trim(),
        history: history,
      );

      final aiMsg = ChatMessage(content: reply, role: MessageRole.ai);

      state = state.copyWith(
        messages: [...state.messages, aiMsg],
        isTyping: false,
      );

      await _persist(aiMsg);
    } catch (e) {
      final errorMsg = ChatMessage(
        content: 'Sorry, I could not respond right now. Please check your connection and try again.',
        role: MessageRole.ai,
        isError: true,
      );

      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isTyping: false,
        errorMessage: 'Connection error. Please try again.',
      );

      await _persist(errorMsg);
    }
  }

  Future<void> _persist(ChatMessage msg) async {
    try {
      final db = await AppDatabase.instance.database;
      await db.insert('chat_messages', {
        'content': msg.content,
        'role': msg.role == MessageRole.user ? 'user' : 'ai',
        'is_error': msg.isError ? 1 : 0,
        'timestamp': msg.timestamp.toIso8601String(),
      });
    } catch (_) {}
  }

  // ── Clear conversation + DB ──────────────────────────────────────
  Future<void> clearChat() async {
    try {
      final db = await AppDatabase.instance.database;
      await db.delete('chat_messages');
    } catch (_) {}
    state = ChatState(messages: [_welcomeMessage()]);
  }

  void clearError() => state = state.copyWith(clearError: true);
}

// ── Welcome message ───────────────────────────────────────────────────
const String kChatWelcomeMessage =
    "Hello! I am your FarmGuardAI Assistant.\n\n"
    "I can help you with:\n"
    "• Livestock health & disease prevention\n"
    "• Crop selection & planting advice\n"
    "• Soil & weather tips\n"
    "• General farming best practices\n\n"
    "What would you like to know today?";

// ── Provider ──────────────────────────────────────────────────────────
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(),
);
