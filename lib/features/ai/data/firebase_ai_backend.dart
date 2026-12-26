import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/ai/data/ai_backend.dart';
import 'package:duo/features/ai/domain/ai_models.dart';

/// Calls the AI problem fixer Cloud Functions (spec §2.4, §2.10).
class FirebaseAiBackend implements AiBackend {
  /// Creates the backend. [region] must match the deployed functions.
  const FirebaseAiBackend({this.region = 'us-central1'});

  /// The Cloud Functions region.
  final String region;

  @override
  Future<AiReply> mediate({required String message, String? sessionId}) async {
    try {
      final data = await _call('aiMediate', {
        'message': message,
        'sessionId': ?sessionId,
      });
      return AiReply(
        sessionId: data['sessionId'] as String? ?? '',
        reply: data['reply'] as String?,
        flag: switch (data['flag']) {
          'crisis' => AiFlag.crisis,
          'safety' => AiFlag.safety,
          _ => null,
        },
      );
    } on FirebaseFunctionsException catch (error) {
      if (error.message == 'upgradeRequired') throw const AiUpgradeRequired();
      rethrow;
    }
  }

  @override
  Future<AiCurrentSession> currentSession() async {
    final data = await _call('aiCurrentSession', const {});
    final rows = data['messages'] as List<dynamic>? ?? const [];
    final notes = data['advice'] as List<dynamic>? ?? const [];
    return AiCurrentSession(
      sessionId: data['sessionId'] as String?,
      turns: [
        for (final row in rows)
          _turnFrom(Map<String, dynamic>.from(row as Map)),
      ],
      advice: [for (final note in notes) note as String],
    );
  }

  AiTurn _turnFrom(Map<String, dynamic> row) {
    final isUser = row['role'] == 'user';
    return AiTurn(
      role: isUser ? AiRole.user : AiRole.ai,
      text: row['text'] as String? ?? '',
      authorName: row['authorName'] as String? ?? '',
      isMine: row['isMine'] as bool? ?? true,
    );
  }

  @override
  Future<void> startApology(String sessionId) async {
    await _apology('aiStartApology', {'sessionId': sessionId});
  }

  @override
  Future<void> submitLetter(String sessionId, String letter) async {
    await _apology('aiSubmitLetter', {
      'sessionId': sessionId,
      'letter': letter,
    });
  }

  @override
  Future<void> acceptApology(String sessionId) async {
    await _apology('aiAcceptApology', {'sessionId': sessionId});
  }

  @override
  Future<AiSessionView> sessionView(String sessionId) async {
    final data = await _apology('aiSessionView', {'sessionId': sessionId});
    return AiSessionView(
      phase: _phaseFrom(data['phase']),
      myLetter: data['myLetter'] as String?,
      partnerLetter: data['partnerLetter'] as String?,
      myAccepted: data['myAccepted'] as bool? ?? false,
      partnerAccepted: data['partnerAccepted'] as bool? ?? false,
    );
  }

  @override
  Future<List<AiSessionSummary>> history() async {
    final data = await _apology('aiSessionHistory', const {});
    final rows = data['sessions'] as List<dynamic>? ?? const [];
    return [
      for (final row in rows)
        _summaryFrom(Map<String, dynamic>.from(row as Map)),
    ];
  }

  AiSessionSummary _summaryFrom(Map<String, dynamic> row) {
    final millis = row['createdAtMs'] as num?;
    return AiSessionSummary(
      sessionId: row['sessionId'] as String,
      phase: _phaseFrom(row['phase']),
      createdAt: millis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis.toInt()),
    );
  }

  AiPhase _phaseFrom(Object? raw) {
    return switch (raw) {
      'apology' => AiPhase.apology,
      'resolved' => AiPhase.resolved,
      _ => AiPhase.active,
    };
  }

  /// Calls an apology function; a server refusal becomes [AiApologyRefused].
  Future<Map<String, dynamic>> _apology(
    String name,
    Map<String, Object?> payload,
  ) async {
    try {
      return await _call(name, payload);
    } on FirebaseFunctionsException catch (error) {
      final code = error.message;
      if (code != null) throw AiApologyRefused(code);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _call(
    String name,
    Map<String, Object?> payload,
  ) async {
    final result = await FirebaseFunctions.instanceFor(region: region)
        .httpsCallable(name)
        .call<dynamic>(payload);
    final raw = result.data;
    return raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
  }
}
