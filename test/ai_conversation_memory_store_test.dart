import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tokigo/features/ai/data/ai_conversation_memory_store.dart';
import 'package:tokigo/features/ai/domain/ai_chat_message.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory hiveDirectory;
  final Uint8List encryptionKey = Uint8List.fromList(
    List<int>.generate(32, (int index) => index + 1),
  );

  setUpAll(() async {
    hiveDirectory = await Directory.systemTemp.createTemp(
      'tokigo-ai-memory-test-',
    );
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveDirectory.exists()) {
      await hiveDirectory.delete(recursive: true);
    }
  });

  test('encrypts and isolates the bounded transcript by account', () async {
    final HiveAiConversationMemoryStore store = HiveAiConversationMemoryStore(
      hiveHomeDirectory: hiveDirectory.path,
      keyLoader: () async => encryptionKey,
    );
    final DateTime savedAt = DateTime.utc(2026, 12, 4, 18);
    final List<AiChatMessage> messages = <AiChatMessage>[
      const AiChatMessage.user('I prefer quiet hotels in Kyoto.'),
      const AiChatMessage.assistant('I will keep that in mind.'),
      const AiChatMessage.assistant('', isDeterministic: true),
    ];

    await store.write('user-1', messages, updatedAt: savedAt);

    final AiConversationSnapshot? restored = await store.read('user-1');
    expect(restored?.updatedAt, savedAt);
    expect(restored?.messages, <AiChatMessage>[
      const AiChatMessage.user('I prefer quiet hotels in Kyoto.'),
      const AiChatMessage.assistant('I will keep that in mind.'),
    ]);
    expect(await store.read('user-2'), isNull);

    final File boxFile = File(
      '${hiveDirectory.path}${Platform.pathSeparator}${HiveAiConversationMemoryStore.boxName}.hive',
    );
    final List<int> bytes = await boxFile.readAsBytes();
    expect(
      utf8.decode(bytes, allowMalformed: true),
      isNot(contains('quiet hotels in Kyoto')),
    );

    await store.clear('user-1');
    expect(await store.read('user-1'), isNull);
  });

  test(
    'caps persisted transcripts at 50 messages and 4000 chars each',
    () async {
      final HiveAiConversationMemoryStore store = HiveAiConversationMemoryStore(
        hiveHomeDirectory: hiveDirectory.path,
        keyLoader: () async => encryptionKey,
      );
      final String longText = 'x' * 4001;
      final List<AiChatMessage> messages = <AiChatMessage>[
        for (int index = 0; index < 60; index++)
          index.isEven
              ? AiChatMessage.user(longText)
              : AiChatMessage.assistant(longText),
      ];

      await store.write(
        'user-1',
        messages,
        updatedAt: DateTime.utc(2026, 12, 4),
      );

      final AiConversationSnapshot? restored = await store.read('user-1');
      expect(restored?.messages, hasLength(50));
      expect(
        restored!.messages.every((message) => message.text.length == 4000),
        isTrue,
      );
    },
  );
}
