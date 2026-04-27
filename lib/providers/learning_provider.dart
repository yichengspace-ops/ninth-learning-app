import 'package:flutter/foundation.dart';
import '../models/chapter.dart';
import '../services/database_service.dart';
import 'package:sqflite/sqflite.dart';

/// 学习状态管理
class LearningProvider extends ChangeNotifier {
  List<Chapter> _chapters = [];
  Map<int, LearningProgress> _progressMap = {};
  int? _currentChapterId;
  int _currentPassNumber = 1;
  List<int> _markedDifficulties = [];
  List<KnowledgePoint> _knowledgePoints = [];
  List<Example> _examples = [];
  
  List<Chapter> get chapters => _chapters;
  Map<int, LearningProgress> get progressMap => _progressMap;
  int? get currentChapterId => _currentChapterId;
  int get currentPassNumber => _currentPassNumber;
  List<int> get markedDifficulties => _markedDifficulties;
  List<KnowledgePoint> get knowledgePoints => _knowledgePoints;
  List<Example> get examples => _examples;
  
  /// 加载章节列表
  Future<void> loadChapters(int courseId) async {
    try {
      final db = await DatabaseService.instance.database;
      final results = await db.query(
        'chapters',
        where: 'course_id = ?',
        whereArgs: [courseId],
        orderBy: 'number ASC',
      );
      
      _chapters = results.map((row) => Chapter.fromJson(row)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('加载章节失败: $e');
    }
  }
  
  /// 加载学习进度
  Future<void> loadProgress(int userId, int courseId) async {
    try {
      final db = await DatabaseService.instance.database;
      
      for (final chapter in _chapters) {
        final results = await db.query(
          'progress',
          where: 'user_id = ? AND chapter_id = ?',
          whereArgs: [userId, chapter.id],
        );
        
        if (results.isNotEmpty) {
          _progressMap[chapter.id] = LearningProgress.fromJson(results.first);
        }
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('加载进度失败: $e');
    }
  }
  
  /// 加载知识点
  Future<void> loadKnowledgePoints(int chapterId) async {
    try {
      final db = await DatabaseService.instance.database;
      final results = await db.query(
        'knowledge_points',
        where: 'chapter_id = ?',
        whereArgs: [chapterId],
        orderBy: 'number ASC',
      );
      
      _knowledgePoints = results.map((row) => KnowledgePoint.fromJson(row)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('加载知识点失败: $e');
    }
  }
  
  /// 加载例题
  Future<void> loadExamples(int chapterId) async {
    try {
      final db = await DatabaseService.instance.database;
      final results = await db.query(
        'examples',
        where: 'chapter_id = ?',
        whereArgs: [chapterId],
        orderBy: 'number ASC',
      );
      
      _examples = results.map((row) => Example.fromJson(row)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('加载例题失败: $e');
    }
  }
  
  /// 设置当前章节
  void setCurrentChapter(int chapterId) {
    _currentChapterId = chapterId;
    notifyListeners();
  }
  
  /// 设置当前遍数
  void setCurrentPass(int passNumber) {
    _currentPassNumber = passNumber;
    notifyListeners();
  }
  
  /// 标记难点
  void markDifficulty(int pointId) {
    if (!_markedDifficulties.contains(pointId)) {
      _markedDifficulties.add(pointId);
      notifyListeners();
    }
  }
  
  /// 取消标记难点
  void unmarkDifficulty(int pointId) {
    _markedDifficulties.remove(pointId);
    notifyListeners();
  }
  
  /// 获取章节进度百分比
  double getChapterProgress(int chapterId) {
    final progress = _progressMap[chapterId];
    if (progress == null) return 0.0;
    
    return (progress.passNumber - 1) / 9 * 100;
  }
  
  /// 获取当前阶段
  String getCurrentStage() {
    if (_currentPassNumber <= 3) return 'understanding';
    if (_currentPassNumber <= 5) return 'memory';
    return 'application';
  }
  
  /// 检查阶段是否解锁
  bool isStageUnlocked(String stage) {
    final progress = _progressMap[_currentChapterId];
    if (progress == null) return stage == 'understanding';
    
    switch (stage) {
      case 'understanding':
        return true;
      case 'memory':
        return progress.passNumber >= 4;
      case 'application':
        return progress.passNumber >= 6;
      default:
        return false;
    }
  }
  
  /// 完成当前遍数
  Future<void> completeCurrentPass(int userId) async {
    if (_currentChapterId == null) return;
    
    try {
      final db = await DatabaseService.instance.database;
      
      final nextPass = _currentPassNumber + 1;
      final nextStage = getCurrentStageForPass(nextPass);
      
      // 更新或插入进度
      final existing = _progressMap[_currentChapterId];
      
      if (existing != null) {
        await db.update(
          'progress',
          {
            'pass_number': nextPass,
            'stage': nextStage,
            'status': nextPass > 9 ? 'completed' : 'in_progress',
            'marked_points': _markedDifficulties.toString(),
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [existing.id],
        );
      } else {
        final id = await db.insert('progress', {
          'user_id': userId,
          'chapter_id': _currentChapterId,
          'pass_number': nextPass,
          'stage': nextStage,
          'status': 'in_progress',
          'marked_points': _markedDifficulties.toString(),
          'duration': 0,
          'updated_at': DateTime.now().toIso8601String(),
        });
        
        _progressMap[_currentChapterId!] = LearningProgress(
          id: id,
          userId: userId,
          chapterId: _currentChapterId!,
          passNumber: nextPass,
          stage: nextStage,
          status: 'in_progress',
          markedPoints: _markedDifficulties,
          updatedAt: DateTime.now(),
        );
      }
      
      _currentPassNumber = nextPass;
      _markedDifficulties = [];
      
      notifyListeners();
    } catch (e) {
      debugPrint('完成遍数失败: $e');
    }
  }
  
  /// 根据遍数获取阶段
  String getCurrentStageForPass(int passNumber) {
    if (passNumber <= 3) return 'understanding';
    if (passNumber <= 5) return 'memory';
    return 'application';
  }
  
  /// 获取章节完成状态
  bool isChapterCompleted(int chapterId) {
    final progress = _progressMap[chapterId];
    if (progress == null) return false;
    return progress.passNumber > 9 || progress.status == 'completed';
  }
  
  /// 获取总进度
  double getTotalProgress() {
    if (_chapters.isEmpty) return 0.0;
    
    int completedCount = 0;
    for (final chapter in _chapters) {
      if (isChapterCompleted(chapter.id)) {
        completedCount++;
      }
    }
    
    return completedCount / _chapters.length * 100;
  }
}