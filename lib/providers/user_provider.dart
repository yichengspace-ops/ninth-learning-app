import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import 'package:sqflite/sqflite.dart';

/// 用户状态管理
class UserProvider extends ChangeNotifier {
  User? _user;
  UserSettings? _settings;
  LearningStats? _stats;
  bool _isLoggedIn = false;
  
  User? get user => _user;
  UserSettings? get settings => _settings;
  LearningStats? get stats => _stats;
  bool get isLoggedIn => _isLoggedIn;
  
  /// 登录
  Future<bool> login(String phone) async {
    try {
      final db = await DatabaseService.instance.database;
      
      // 查找用户
      final results = await db.query(
        'users',
        where: 'phone = ?',
        whereArgs: [phone],
      );
      
      if (results.isNotEmpty) {
        _user = User.fromJson(results.first);
        _isLoggedIn = true;
        
        // 加载设置
        await _loadSettings();
        
        // 加载统计
        await _loadStats();
        
        // 保存登录状态
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', _user!.id);
        await prefs.setString('phone', phone);
        
        notifyListeners();
        return true;
      }
      
      return false;
    } catch (e) {
      debugPrint('登录失败: $e');
      return false;
    }
  }
  
  /// 注册
  Future<bool> register(String phone, String nickname) async {
    try {
      final db = await DatabaseService.instance.database;
      
      final userId = await db.insert('users', {
        'phone': phone,
        'nickname': nickname,
        'grade': '初二',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      
      // 创建默认设置
      await db.insert('user_settings', {
        'user_id': userId,
        'notification_enabled': 1,
        'study_reminder_time': '19:00',
        'sleep_reminder_time': '22:00',
        'weekly_report_enabled': 1,
        'weekly_report_time': '20:00',
      });
      
      // 查询新用户
      final results = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      if (results.isNotEmpty) {
        _user = User.fromJson(results.first);
        _isLoggedIn = true;
        
        await _loadSettings();
        _stats = LearningStats();
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', userId);
        await prefs.setString('phone', phone);
        
        notifyListeners();
        return true;
      }
      
      return false;
    } catch (e) {
      debugPrint('注册失败: $e');
      return false;
    }
  }
  
  /// 自动登录
  Future<void> autoLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');
      
      if (userId != null) {
        final db = await DatabaseService.instance.database;
        final results = await db.query(
          'users',
          where: 'id = ?',
          whereArgs: [userId],
        );
        
        if (results.isNotEmpty) {
          _user = User.fromJson(results.first);
          _isLoggedIn = true;
          
          await _loadSettings();
          await _loadStats();
          
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('自动登录失败: $e');
    }
  }
  
  /// 加载设置
  Future<void> _loadSettings() async {
    if (_user == null) return;
    
    try {
      final db = await DatabaseService.instance.database;
      final results = await db.query(
        'user_settings',
        where: 'user_id = ?',
        whereArgs: [_user!.id],
      );
      
      if (results.isNotEmpty) {
        _settings = UserSettings.fromJson(results.first);
      } else {
        _settings = UserSettings(userId: _user!.id);
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('加载设置失败: $e');
    }
  }
  
  /// 加载统计
  Future<void> _loadStats() async {
    if (_user == null) return;
    
    try {
      final db = await DatabaseService.instance.database;
      
      // 计算总学习时长
      final progressResults = await db.query(
        'progress',
        where: 'user_id = ?',
        whereArgs: [_user!.id],
      );
      
      int totalDuration = 0;
      int completedPasses = 0;
      
      for (final row in progressResults) {
        totalDuration += row['duration'] as int? ?? 0;
        if (row['status'] == 'completed') {
          completedPasses++;
        }
      }
      
      // 计算攻克难点数
      final errorResults = await db.query(
        'errors',
        where: 'user_id = ? AND status = ?',
        whereArgs: [_user!.id, 'mastered'],
      );
      
      final conqueredDifficulties = errorResults.length;
      
      // 计算积分
      final achievementResults = await db.query(
        'achievements',
        where: 'user_id = ?',
        whereArgs: [_user!.id],
      );
      
      int totalPoints = 0;
      for (final row in achievementResults) {
        final type = row['achievement_type'] as String;
        final info = Achievement.getAchievementInfo(type);
        totalPoints += info['points'] as int;
      }
      
      _stats = LearningStats(
        totalDuration: totalDuration,
        completedPasses: completedPasses,
        conqueredDifficulties: conqueredDifficulties,
        totalPoints: totalPoints,
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('加载统计失败: $e');
    }
  }
  
  /// 更新设置
  Future<void> updateSettings(UserSettings newSettings) async {
    if (_user == null) return;
    
    try {
      final db = await DatabaseService.instance.database;
      
      await db.update(
        'user_settings',
        newSettings.toJson(),
        where: 'user_id = ?',
        whereArgs: [_user!.id],
      );
      
      _settings = newSettings;
      notifyListeners();
    } catch (e) {
      debugPrint('更新设置失败: $e');
    }
  }
  
  /// 更新昵称
  Future<void> updateNickname(String nickname) async {
    if (_user == null) return;
    
    try {
      final db = await DatabaseService.instance.database;
      
      await db.update(
        'users',
        {
          'nickname': nickname,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [_user!.id],
      );
      
      _user = User(
        id: _user!.id,
        phone: _user!.phone,
        nickname: nickname,
        avatar: _user!.avatar,
        grade: _user!.grade,
        createdAt: _user!.createdAt,
        updatedAt: DateTime.now(),
      );
      
      notifyListeners();
    } catch (e) {
      debugPrint('更新昵称失败: $e');
    }
  }
  
  /// 登出
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('phone');
    
    _user = null;
    _settings = null;
    _stats = null;
    _isLoggedIn = false;
    
    notifyListeners();
  }
}