import 'package:dio/dio.dart';
import '../config/app_config.dart';

// ─── Response model ───────────────────────────────────────────────────────────

/// Standard JSON response from the FastAPI backend.
///
/// Expected shape:
/// ```json
/// {
///   "bot_response": "Hello!",
///   "emotion_tag": "happy"   // optional
/// }
/// ```
class BotResponse {
  final String botResponse;
  final String? emotionTag;

  const BotResponse({required this.botResponse, this.emotionTag});

  factory BotResponse.fromJson(Map<String, dynamic> json) => BotResponse(
        botResponse: json['bot_response'] as String? ?? '',
        emotionTag: json['emotion_tag'] as String?,
      );
}

// ─── API client ───────────────────────────────────────────────────────────────

/// HTTP client wrapping the FastAPI AI backend.
///
/// Request payload sent to [AppConfig.chatEndpoint]:
/// ```json
/// {
///   "user_id": "user_001",
///   "message_content": "...",
///   "timestamp": "2024-01-01T12:00:00.000Z"
/// }
/// ```
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: AppConfig.requestTimeout,
        receiveTimeout: AppConfig.requestTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // ── CORS ───────────────────────────────────────────────────────────
          // When the Flutter web app runs in a browser, the browser enforces
          // CORS. Make sure your FastAPI backend includes:
          //   from fastapi.middleware.cors import CORSMiddleware
          //   app.add_middleware(CORSMiddleware, allow_origins=["*"], ...)
          // Add any Authorization header here if your backend requires it:
          // 'Authorization': 'Bearer <token>',
        },
      ),
    );
  }

  /// Send [messageContent] to the backend and return the bot's reply.
  ///
  /// Throws a [DioException] on network/timeout errors — the caller is
  /// responsible for catching and surfacing the error to the user.
  Future<BotResponse> sendMessage({
    required String userId,
    required String messageContent,
    required DateTime timestamp,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConfig.chatEndpoint,
      data: {
        'user_id': userId,
        'message_content': messageContent,
        'timestamp': timestamp.toIso8601String(),
      },
    );

    if (response.data == null) {
      throw Exception('Empty response from server');
    }
    return BotResponse.fromJson(response.data!);
  }
}
