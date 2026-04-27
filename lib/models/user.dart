/// 用户模型
class User {
  final int id;
  final String phone;
  final String nickname;
  final String? avatar;
  final String grade;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  User({
    required this.id,
    required this.phone,
    required this.nickname,
    this.avatar,
    this.grade = '初二',
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      phone: json['phone'],
      nickname: json['nickname'],
      avatar: json['avatar'],
      grade: json['grade'] ?? '初二',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'nickname': nickname,
      'avatar': avatar,
      'grade': grade,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

/// 用户设置
class UserSettings {
  final int userId;
  final bool notificationEnabled;
  final String studyReminderTime;
  final String sleepReminderTime;
  final bool weeklyReportEnabled;
  final String weeklyReportTime;
  
  UserSettings({
    required this.userId,
    this.notificationEnabled = true,
    this.studyReminderTime = '19:00',
    this.sleepReminderTime = '22:00',
    this.weeklyReportEnabled = true,
    this.weeklyReportTime = '20:00',
  });
  
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      userId: json['user_id'],
      notificationEnabled: json['notification_enabled'] ?? true,
      studyReminderTime: json['study_reminder_time'] ?? '19:00',
      sleepReminderTime: json['sleep_reminder_time'] ?? '22:00',
      weeklyReportEnabled: json['weekly_report_enabled'] ?? true,
      weeklyReportTime: json['weekly_report_time'] ?? '20:00',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'notification_enabled': notificationEnabled,
      'study_reminder_time': studyReminderTime,
      'sleep_reminder_time': sleepReminderTime,
      'weekly_report_enabled': weeklyReportEnabled,
      'weekly_report_time': weeklyReportTime,
    };
  }
}

/// 学习统计
class LearningStats {
  final int totalDuration; // 总学习时长（秒）
  final int completedPasses; // 完成的遍数
  final int conqueredDifficulties; // 攻克的难点数
  final int reducedErrors; // 减少的错题数
  final int currentStreak; // 连续学习天数
  final int totalPoints; // 总积分
  
  LearningStats({
    this.totalDuration = 0,
    this.completedPasses = 0,
    this.conqueredDifficulties = 0,
    this.reducedErrors = 0,
    this.currentStreak = 0,
    this.totalPoints = 0,
  });
  
  factory LearningStats.fromJson(Map<String, dynamic> json) {
    return LearningStats(
      totalDuration: json['total_duration'] ?? 0,
      completedPasses: json['completed_passes'] ?? 0,
      conqueredDifficulties: json['conquered_difficulties'] ?? 0,
      reducedErrors: json['reduced_errors'] ?? 0,
      currentStreak: json['current_streak'] ?? 0,
      totalPoints: json['total_points'] ?? 0,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'total_duration': totalDuration,
      'completed_passes': completedPasses,
      'conquered_difficulties': conqueredDifficulties,
      'reduced_errors': reducedErrors,
      'current_streak': currentStreak,
      'total_points': totalPoints,
    };
  }
  
  /// 格式化时长
  String getFormattedDuration() {
    final hours = totalDuration ~/ 3600;
    final minutes = (totalDuration % 3600) ~/ 60;
    if (hours > 0) {
      return '$hours小时$minutes分钟';
    }
    return '$minutes分钟';
  }
}