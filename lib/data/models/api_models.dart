class ApiChatResponse {
  final String response;
  final String sessionId;
  final String? sessionTitle;
  final String model;
  final int contextSources;
  final List<String> followUp;
  final int? remaining;

  const ApiChatResponse({
    required this.response,
    required this.sessionId,
    required this.sessionTitle,
    required this.model,
    required this.contextSources,
    required this.followUp,
    this.remaining,
  });

  factory ApiChatResponse.fromMap(Map<String, dynamic> map) {
    final rawFollowUp = map['followUp'] as List<dynamic>? ?? [];

    return ApiChatResponse(
      response: map['response'] ?? '',
      sessionId: map['sessionId'] ?? '',
      sessionTitle: map['sessionTitle'] as String?,
      model: map['model'] ?? '',
      contextSources: map['contextSources'] ?? 0,
      followUp: rawFollowUp.map((e) => e.toString()).toList(),
      remaining: map['remaining'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'response': response,
      'sessionId': sessionId,
      'sessionTitle': sessionTitle,
      'model': model,
      'contextSources': contextSources,
      'followUp': followUp,
      'remaining': remaining,
    };
  }
}

class ApiSessionInfo {
  final String sessionId;
  final String userId;
  final String title;
  final String? reflectionId;
  final int turnCount;
  final DateTime createdAt;
  final DateTime lastActivity;
  final bool active;

  const ApiSessionInfo({
    required this.sessionId,
    required this.userId,
    required this.title,
    required this.reflectionId,
    required this.turnCount,
    required this.createdAt,
    required this.lastActivity,
    required this.active,
  });

  factory ApiSessionInfo.fromMap(Map<String, dynamic> map) {
    return ApiSessionInfo(
      sessionId: map['sessionId'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      reflectionId: map['reflectionId'] as String?,
      turnCount: map['turnCount'] ?? 0,
      createdAt: _parseDateTime(map['createdAt']),
      lastActivity: _parseDateTime(map['lastActivity']),
      active: map['active'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'userId': userId,
      'title': title,
      'reflectionId': reflectionId,
      'turnCount': turnCount,
      'createdAt': createdAt.toIso8601String(),
      'lastActivity': lastActivity.toIso8601String(),
      'active': active,
    };
  }
}

class ApiAIToolResponse {
  final String id;
  final String title;
  final String snippet;
  final List<String> tags;
  final DateTime date;
  final String tool;

  const ApiAIToolResponse({
    required this.id,
    required this.title,
    required this.snippet,
    required this.tags,
    required this.date,
    required this.tool,
  });

  factory ApiAIToolResponse.fromMap(Map<String, dynamic> map) {
    final rawTags = map['tags'] as List<dynamic>? ?? [];

    return ApiAIToolResponse(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      snippet: map['snippet'] ?? '',
      tags: rawTags.map((e) => e.toString()).toList(),
      date: _parseDateTime(map['date']),
      tool: map['tool'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'snippet': snippet,
      'tags': tags,
      'date': date.toIso8601String(),
      'tool': tool,
    };
  }
}

class ApiUserProfile {
  final String userId;
  final String displayName;
  final String gender;
  final int totalXp;
  final int currentLevel;
  final int currentStreak;
  final String personalitySummary;
  final String emotionalState;
  final List<String> recurringThemes;
  final String spiritualProgress;
  final DateTime lastUpdated;
  final int version;
  final int conversationCount;

  const ApiUserProfile({
    required this.userId,
    required this.displayName,
    required this.gender,
    required this.totalXp,
    required this.currentLevel,
    required this.currentStreak,
    required this.personalitySummary,
    required this.emotionalState,
    required this.recurringThemes,
    required this.spiritualProgress,
    required this.lastUpdated,
    required this.version,
    required this.conversationCount,
  });

  factory ApiUserProfile.fromMap(Map<String, dynamic> map) {
    final rawRecurringThemes = map['recurringThemes'] as List<dynamic>? ?? [];

    return ApiUserProfile(
      userId: map['user_id'] ?? '',
      displayName: map['displayName'] ?? map['display_name'] ?? '',
      gender: map['gender'] ?? '',
      totalXp: map['totalXp'] ?? map['total_xp'] ?? 0,
      currentLevel: map['currentLevel'] ?? map['current_level'] ?? 0,
      currentStreak: map['currentStreak'] ?? map['current_streak'] ?? 0,
      personalitySummary:
          map['personalitySummary'] ?? map['personality_summary'] ?? '',
      emotionalState: map['emotionalState'] ?? map['emotional_state'] ?? '',
      recurringThemes: rawRecurringThemes.map((e) => e.toString()).toList(),
      spiritualProgress:
          map['spiritualProgress'] ?? map['spiritual_progress'] ?? '',
      lastUpdated: _parseDateTime(map['lastUpdated'] ?? map['last_updated']),
      version: map['version'] ?? 0,
      conversationCount:
          map['conversationCount'] ?? map['conversation_count'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'display_name': displayName,
      'gender': gender,
      'total_xp': totalXp,
      'current_level': currentLevel,
      'current_streak': currentStreak,
      'personality_summary': personalitySummary,
      'emotional_state': emotionalState,
      'recurring_themes': recurringThemes,
      'spiritual_progress': spiritualProgress,
      'last_updated': lastUpdated.toIso8601String(),
      'version': version,
      'conversation_count': conversationCount,
    };
  }
}

class ApiSemanticProfile {
  final List<String> keywords;
  final String emotionalTarget;
  final String emotionalOutcome;
  final String depthLevel;

  const ApiSemanticProfile({
    required this.keywords,
    required this.emotionalTarget,
    required this.emotionalOutcome,
    required this.depthLevel,
  });

  factory ApiSemanticProfile.fromMap(Map<String, dynamic> map) {
    final rawKeywords = map['keywords'] as List<dynamic>? ?? [];
    return ApiSemanticProfile(
      keywords: rawKeywords.map((e) => e.toString()).toList(),
      emotionalTarget: map['emotionalTarget'] ?? map['emotional_target'] ?? '',
      emotionalOutcome:
          map['emotionalOutcome'] ?? map['emotional_outcome'] ?? '',
      depthLevel: map['depthLevel'] ?? map['depth_level'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'keywords': keywords,
      'emotionalTarget': emotionalTarget,
      'emotionalOutcome': emotionalOutcome,
      'depthLevel': depthLevel,
    };
  }
}

class ApiAIConfig {
  final String analysisInstruction;
  final List<String> followUpSuggestions;

  const ApiAIConfig({
    required this.analysisInstruction,
    required this.followUpSuggestions,
  });

  factory ApiAIConfig.fromMap(Map<String, dynamic> map) {
    final rawSuggestions = map['followUpSuggestions'] as List<dynamic>? ?? [];
    return ApiAIConfig(
      analysisInstruction:
          map['analysisInstruction'] ?? map['analysis_instruction'] ?? '',
      followUpSuggestions: rawSuggestions.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'analysisInstruction': analysisInstruction,
      'followUpSuggestions': followUpSuggestions,
    };
  }
}

class ApiPromptGenerateRequest {
  final String title;
  final String description;
  final String categoryId;

  const ApiPromptGenerateRequest({
    required this.title,
    required this.description,
    required this.categoryId,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'categoryId': categoryId,
    };
  }
}

class ApiPromptGenerateResponse {
  final List<String> guidingQuestions;
  final List<String> scriptureReferences;
  final String reflection;
  final int estimatedMinutes;
  final ApiSemanticProfile semanticProfile;
  final ApiAIConfig aiConfig;
  final String? embeddingPayload;

  const ApiPromptGenerateResponse({
    required this.guidingQuestions,
    required this.scriptureReferences,
    required this.reflection,
    required this.estimatedMinutes,
    required this.semanticProfile,
    required this.aiConfig,
    required this.embeddingPayload,
  });

  factory ApiPromptGenerateResponse.fromMap(Map<String, dynamic> map) {
    final rawQuestions = map['guidingQuestions'] as List<dynamic>? ?? [];
    final rawReferences = map['scriptureReferences'] as List<dynamic>? ?? [];
    return ApiPromptGenerateResponse(
      guidingQuestions: rawQuestions.map((e) => e.toString()).toList(),
      scriptureReferences: rawReferences.map((e) => e.toString()).toList(),
      reflection: map['reflection'] ?? '',
      estimatedMinutes: map['estimatedMinutes'] ?? 0,
      semanticProfile: ApiSemanticProfile.fromMap(
        map['semanticProfile'] as Map<String, dynamic>? ?? {},
      ),
      aiConfig: ApiAIConfig.fromMap(
        map['aiConfig'] as Map<String, dynamic>? ?? {},
      ),
      embeddingPayload: map['embeddingPayload'] as String?,
    );
  }
}

class ApiReflectionCreate {
  final String id;
  final bool isSystem;
  final String categoryId;
  final String title;
  final String description;
  final List<String> guidingQuestions;
  final List<String> scriptureReferences;
  final String reflection;
  final int order;
  final int estimatedMinutes;
  final Map<String, dynamic>? semanticProfile;
  final Map<String, dynamic>? aiConfig;
  final String? embeddingPayload;

  const ApiReflectionCreate({
    required this.id,
    this.isSystem = true,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.guidingQuestions,
    required this.scriptureReferences,
    required this.reflection,
    required this.order,
    required this.estimatedMinutes,
    this.semanticProfile,
    this.aiConfig,
    this.embeddingPayload,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'isSystem': isSystem,
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'guidingQuestions': guidingQuestions,
      'scriptureReferences': scriptureReferences,
      'reflection': reflection,
      'order': order,
      'estimatedMinutes': estimatedMinutes,
      if (semanticProfile != null) 'semanticProfile': semanticProfile,
      if (aiConfig != null) 'aiConfig': aiConfig,
      if (embeddingPayload != null) 'embeddingPayload': embeddingPayload,
    };
  }
}

class ApiUserAnswer {
  final String reflectionId;
  final String content;

  const ApiUserAnswer({required this.reflectionId, required this.content});

  Map<String, dynamic> toMap() {
    return {'reflectionId': reflectionId, 'content': content};
  }
}

class ApiSessionTurn {
  final String role;
  final String content;
  final String timestamp;

  const ApiSessionTurn({
    required this.role,
    required this.content,
    required this.timestamp,
  });

  factory ApiSessionTurn.fromMap(Map<String, dynamic> map) {
    return ApiSessionTurn(
      role: map['role'] ?? '',
      content: map['content'] ?? '',
      timestamp: map['timestamp'] ?? '',
    );
  }
}

class ApiSessionDetail {
  final String sessionId;
  final String title;
  final List<ApiSessionTurn> turns;
  final int turnCount;

  const ApiSessionDetail({
    required this.sessionId,
    required this.title,
    required this.turns,
    required this.turnCount,
  });

  factory ApiSessionDetail.fromMap(Map<String, dynamic> map) {
    final rawTurns = map['turns'] as List<dynamic>? ?? [];
    return ApiSessionDetail(
      sessionId: map['sessionId'] ?? '',
      title: map['title'] ?? '',
      turns: rawTurns
          .map((e) => ApiSessionTurn.fromMap(e as Map<String, dynamic>))
          .toList(),
      turnCount: map['turnCount'] ?? 0,
    );
  }
}

DateTime _parseDateTime(dynamic value) {
  if (value == null) {
    return DateTime.now();
  }

  if (value is DateTime) {
    return value;
  }

  return DateTime.parse(value.toString());
}
