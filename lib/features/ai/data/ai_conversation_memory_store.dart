import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';

import 'package:tokigo/core/storage/storage_bootstrap.dart';
import 'package:tokigo/features/ai/domain/ai_chat_message.dart';

/// A bounded local transcript used to restore recent chat context after a
/// restart. Explicit long-term preferences remain on the authenticated API.
class AiConversationSnapshot {
  const AiConversationSnapshot({
    required this.messages,
    required this.updatedAt,
  });

  final List<AiChatMessage> messages;
  final DateTime updatedAt;
}

abstract interface class AiConversationMemoryStore {
  Future<AiConversationSnapshot?> read(String userId);

  Future<void> write(
    String userId,
    List<AiChatMessage> messages, {
    required DateTime updatedAt,
  });

  Future<void> clear(String userId);
}

typedef AiConversationKeyLoader = Future<Uint8List> Function();

/// Encrypted Hive storage for recent authenticated AI conversations.
///
/// The AES key lives in OS secure storage. If secure storage is unavailable,
/// this store fails closed and the AI conversation continues without disk
/// persistence. Guest conversations are intentionally not stored here.
class HiveAiConversationMemoryStore implements AiConversationMemoryStore {
  // Keep injectable constructor names while keeping implementation fields private.
  HiveAiConversationMemoryStore({
    FlutterSecureStorage? secureStorage,
    AiConversationKeyLoader? keyLoader,
    String? hiveHomeDirectory,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       // ignore: prefer_initializing_formals
       _keyLoader = keyLoader,
       // ignore: prefer_initializing_formals
       _hiveHomeDirectory = hiveHomeDirectory;

  static const String boxName = 'tokigo_ai_conversations';
  static const String _keyName = 'tokigo_ai_conversation_hive_key_v1';
  static const int _schemaVersion = 1;
  static const int _maxMessages = 50;
  static const int _maxMessageLength = 4000;

  final FlutterSecureStorage _secureStorage;
  final AiConversationKeyLoader? _keyLoader;
  final String? _hiveHomeDirectory;
  Future<Box<Map>>? _boxFuture;

  Future<Box<Map>> _openBox() async {
    final existing = _boxFuture;
    if (existing != null) return existing;

    final opening = _openEncryptedBox();
    _boxFuture = opening;
    try {
      return await opening;
    } catch (_) {
      _boxFuture = null;
      rethrow;
    }
  }

  Future<Box<Map>> _openEncryptedBox() async {
    final String? homeDirectory = _hiveHomeDirectory;
    if (homeDirectory == null) {
      await StorageBootstrap.ensureReady();
    } else {
      Hive.init(homeDirectory);
    }
    if (Hive.isBoxOpen(boxName)) return Hive.box<Map>(boxName);

    final Uint8List key = await (_keyLoader?.call() ?? _loadOrCreateKey());
    if (key.length != 32) {
      throw StateError('AI conversation encryption key must be 32 bytes.');
    }
    return Hive.openBox<Map>(boxName, encryptionCipher: HiveAesCipher(key));
  }

  Future<Uint8List> _loadOrCreateKey() async {
    final String? saved = await _secureStorage.read(key: _keyName);
    if (saved != null) {
      final Uint8List key = Uint8List.fromList(base64Url.decode(saved));
      if (key.length != 32) {
        throw StateError('Stored AI conversation key is invalid.');
      }
      return key;
    }

    final random = math.Random.secure();
    final Uint8List key = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    await _secureStorage.write(key: _keyName, value: base64UrlEncode(key));
    return key;
  }

  @override
  Future<AiConversationSnapshot?> read(String userId) async {
    final String scope = userId.trim();
    if (scope.isEmpty) return null;

    final Map? raw = (await _openBox()).get(_scopeKey(scope));
    if (raw == null) return null;
    final Object? version = raw['version'];
    final Object? timestamp = raw['updatedAt'];
    final Object? rawMessages = raw['messages'];
    if (version != _schemaVersion ||
        timestamp is! String ||
        rawMessages is! List) {
      return null;
    }

    final DateTime? updatedAt = DateTime.tryParse(timestamp);
    if (updatedAt == null) return null;

    final List<AiChatMessage> messages = <AiChatMessage>[];
    for (final Object? item in rawMessages) {
      if (item is! Map) continue;
      final String role = item['role']?.toString() ?? '';
      final String text = item['text']?.toString().trim() ?? '';
      if (text.isEmpty || (role != 'user' && role != 'assistant')) {
        continue;
      }
      messages.add(
        role == 'user'
            ? AiChatMessage.user(text)
            : AiChatMessage.assistant(text),
      );
    }

    return AiConversationSnapshot(
      messages: messages.length > _maxMessages
          ? messages.sublist(messages.length - _maxMessages)
          : messages,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<void> write(
    String userId,
    List<AiChatMessage> messages, {
    required DateTime updatedAt,
  }) async {
    final String scope = userId.trim();
    if (scope.isEmpty) return;

    final List<Map<String, String>> transcript = <Map<String, String>>[
      for (final AiChatMessage message in messages)
        if (message.text.trim().isNotEmpty)
          <String, String>{
            'role': message.isUser ? 'user' : 'assistant',
            'text': message.text.trim().length > _maxMessageLength
                ? message.text.trim().substring(0, _maxMessageLength)
                : message.text.trim(),
          },
    ];
    final List<Map<String, String>> bounded = transcript.length > _maxMessages
        ? transcript.sublist(transcript.length - _maxMessages)
        : transcript;

    await (await _openBox()).put(_scopeKey(scope), <String, Object>{
      'version': _schemaVersion,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'messages': bounded,
    });
  }

  @override
  Future<void> clear(String userId) async {
    final String scope = userId.trim();
    if (scope.isEmpty) return;
    await (await _openBox()).delete(_scopeKey(scope));
  }

  String _scopeKey(String userId) =>
      sha256.convert(utf8.encode(userId)).toString();
}
