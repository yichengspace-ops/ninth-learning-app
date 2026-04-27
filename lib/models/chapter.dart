/// 章节模型
class Chapter {
  final int id;
  final int courseId;
  final int number;
  final String name;
  final int knowledgeCount;
  final int exampleCount;
  final String summary;
  
  Chapter({
    required this.id,
    required this.courseId,
    required this.number,
    required this.name,
    required this.knowledgeCount,
    required this.exampleCount,
    required this.summary,
  });
  
  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'],
      courseId: json['course_id'],
      number: json['number'],
      name: json['name'],
      knowledgeCount: json['knowledge_count'],
      exampleCount: json['example_count'],
      summary: json['summary'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'number': number,
      'name': name,
      'knowledge_count': knowledgeCount,
      'example_count': exampleCount,
      'summary': summary,
    };
  }
}

/// 知识点模型
class KnowledgePoint {
  final int id;
  final int chapterId;
  final int number;
  final String title;
  final String content;
  final String? videoUrl;
  final int difficulty; // 1-5
  
  KnowledgePoint({
    required this.id,
    required this.chapterId,
    required this.number,
    required this.title,
    required this.content,
    this.videoUrl,
    this.difficulty = 3,
  });
  
  factory KnowledgePoint.fromJson(Map<String, dynamic> json) {
    return KnowledgePoint(
      id: json['id'],
      chapterId: json['chapter_id'],
      number: json['number'],
      title: json['title'],
      content: json['content'],
      videoUrl: json['video_url'],
      difficulty: json['difficulty'] ?? 3,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'number': number,
      'title': title,
      'content': content,
      'video_url': videoUrl,
      'difficulty': difficulty,
    };
  }
}

/// 例题模型
class Example {
  final int id;
  final int chapterId;
  final int number;
  final String title;
  final String content;
  final String solution;
  final String? videoUrl;
  final List<int> knowledgeIds;
  
  Example({
    required this.id,
    required this.chapterId,
    required this.number,
    required this.title,
    required this.content,
    required this.solution,
    this.videoUrl,
    this.knowledgeIds = const [],
  });
  
  factory Example.fromJson(Map<String, dynamic> json) {
    return Example(
      id: json['id'],
      chapterId: json['chapter_id'],
      number: json['number'],
      title: json['title'],
      content: json['content'],
      solution: json['solution'],
      videoUrl: json['video_url'],
      knowledgeIds: json['knowledge_ids'] != null 
          ? List<int>.from(json['knowledge_ids']) 
          : [],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'number': number,
      'title': title,
      'content': content,
      'solution': solution,
      'video_url': videoUrl,
      'knowledge_ids': knowledgeIds,
    };
  }
}

/// 学习进度模型
class LearningProgress {
  final int id;
  final int userId;
  final int chapterId;
  final int passNumber; // 1-9
  final String stage; // understanding, memory, application
  final String status; // in_progress, completed
  final List<int> markedPoints; // 标记的难点
  final int duration; // 学习时长（秒）
  final DateTime updatedAt;
  
  LearningProgress({
    required this.id,
    required this.userId,
    required this.chapterId,
    required this.passNumber,
    required this.stage,
    required this.status,
    this.markedPoints = const [],
    this.duration = 0,
    required this.updatedAt,
  });
  
  factory LearningProgress.fromJson(Map<String, dynamic> json) {
    return LearningProgress(
      id: json['id'],
      userId: json['user_id'],
      chapterId: json['chapter_id'],
      passNumber: json['pass_number'],
      stage: json['stage'],
      status: json['status'],
      markedPoints: json['marked_points'] != null 
          ? List<int>.from(json['marked_points']) 
          : [],
      duration: json['duration'] ?? 0,
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'chapter_id': chapterId,
      'pass_number': passNumber,
      'stage': stage,
      'status': status,
      'marked_points': markedPoints,
      'duration': duration,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
  
  /// 获取阶段名称
  static String getStageName(String stage) {
    switch (stage) {
      case 'understanding':
        return '理解阶段';
      case 'memory':
        return '记忆阶段';
      case 'application':
        return '应用阶段';
      default:
        return '未知阶段';
    }
  }
  
  /// 获取遍数名称
  static String getPassName(int passNumber) {
    switch (passNumber) {
      case 1:
        return '第1遍：破冰浏览';
      case 2:
        return '第2遍：攻克难点';
      case 3:
        return '第3遍：搞清结构';
      case 4:
        return '第4遍：浓缩成纸';
      case 5:
        return '第5遍：强制记忆';
      case 6:
        return '第6遍：研究例题';
      case 7:
        return '第7遍：攻克例题难点';
      case 8:
        return '第8遍：练习步骤';
      case 9:
        return '第9遍：应用巩固';
      default:
        return '未知遍数';
    }
  }
}

/// 错题模型
class ErrorQuestion {
  final int id;
  final int userId;
  final int exampleId;
  final String errorType;
  final int practiceCount;
  final int correctCount;
  final String status; // pending, practicing, mastered
  final DateTime createdAt;
  final DateTime updatedAt;
  
  ErrorQuestion({
    required this.id,
    required this.userId,
    required this.exampleId,
    required this.errorType,
    this.practiceCount = 0,
    this.correctCount = 0,
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory ErrorQuestion.fromJson(Map<String, dynamic> json) {
    return ErrorQuestion(
      id: json['id'],
      userId: json['user_id'],
      exampleId: json['example_id'],
      errorType: json['error_type'],
      practiceCount: json['practice_count'] ?? 0,
      correctCount: json['correct_count'] ?? 0,
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'example_id': exampleId,
      'error_type': errorType,
      'practice_count': practiceCount,
      'correct_count': correctCount,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
  
  /// 获取熟练度等级
  int getProficiencyLevel() {
    if (practiceCount == 0) return 0;
    final ratio = correctCount / practiceCount;
    if (ratio >= 0.9) return 5;
    if (ratio >= 0.7) return 4;
    if (ratio >= 0.5) return 3;
    if (ratio >= 0.3) return 2;
    return 1;
  }
}

/// 成就模型
class Achievement {
  final int id;
  final int userId;
  final String achievementType;
  final DateTime unlockedAt;
  
  Achievement({
    required this.id,
    required this.userId,
    required this.achievementType,
    required this.unlockedAt,
  });
  
  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      userId: json['user_id'],
      achievementType: json['achievement_type'],
      unlockedAt: DateTime.parse(json['unlocked_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'achievement_type': achievementType,
      'unlocked_at': unlockedAt.toIso8601String(),
    };
  }
  
  /// 获取成就信息
  static Map<String, dynamic> getAchievementInfo(String type) {
    const achievements = {
      'beginner': {'name': '初学者', 'points': 10, 'icon': '🎯'},
      'understanding_master': {'name': '理解达人', 'points': 30, 'icon': '🧠'},
      'memory_master': {'name': '记忆达人', 'points': 30, 'icon': '📝'},
      'application_master': {'name': '应用达人', 'points': 30, 'icon': '💡'},
      'chapter_master': {'name': '章节大师', 'points': 50, 'icon': '🏆'},
      'physics_master': {'name': '物理达人', 'points': 100, 'icon': '⚛️'},
      'persistent': {'name': '坚持者', 'points': 20, 'icon': '🔥'},
      'night_owl': {'name': '夜猫子', 'points': 20, 'icon': '🦉'},
      'error_terminator': {'name': '错题终结者', 'points': 50, 'icon': '⚔️'},
    };
    return achievements[type] ?? {'name': '未知成就', 'points': 0, 'icon': '❓'};
  }
}