import 'package:cloud_firestore/cloud_firestore.dart';

class AkashicRecord {
  final String id;
  final String title;
  final String snippet;
  final List<String> tags;
  final DateTime date;
  final String? tool;
  final String? mood;
  final double? emotionalIntensity;
  final String? keyInsight;
  final int? turnCount;

  const AkashicRecord({
    required this.id,
    required this.title,
    required this.snippet,
    required this.tags,
    required this.date,
    this.tool,
    this.mood,
    this.emotionalIntensity,
    this.keyInsight,
    this.turnCount,
  });

  factory AkashicRecord.fromMap(String id, Map<String, dynamic> data) {
    final rawTags = data['tags'] as List<dynamic>? ?? [];

    double? intensity;
    final rawIntensity = data['emotionalIntensity'];
    if (rawIntensity is num) {
      intensity = rawIntensity.toDouble().clamp(0.0, 1.0);
    }

    int? turns;
    final rawTurns = data['turnCount'];
    if (rawTurns is num) {
      turns = rawTurns.toInt();
    }

    return AkashicRecord(
      id: id,
      title: data['title'] ?? '',
      snippet: data['snippet'] ?? '',
      tags: rawTags.map((e) => e.toString()).toList(),
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tool: data['tool'],
      mood: data['mood'],
      emotionalIntensity: intensity,
      keyInsight: data['keyInsight'],
      turnCount: turns,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'snippet': snippet,
      'tags': tags,
      'date': FieldValue.serverTimestamp(),
      if (tool != null) 'tool': tool,
      if (mood != null) 'mood': mood,
      if (emotionalIntensity != null) 'emotionalIntensity': emotionalIntensity,
      if (keyInsight != null) 'keyInsight': keyInsight,
      if (turnCount != null) 'turnCount': turnCount,
    };
  }
}
