import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// 通知服务
class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  NotificationService._internal();
  
  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }
  
  void _onNotificationTapped(NotificationResponse response) {
    // 处理通知点击事件
    final payload = response.payload;
    if (payload != null) {
      // 根据payload跳转到对应页面
    }
  }
  
  /// 显示学习提醒通知
  Future<void> showStudyReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'study_reminder',
      '学习提醒',
      channelDescription: '每日学习提醒通知',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(
      1,
      '📚 学习时间',
      '今天的学习任务还没完成，快来学习吧！',
      details,
      payload: 'study_reminder',
    );
  }
  
  /// 显示睡前冥想提醒
  Future<void> showSleepReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'sleep_reminder',
      '睡前提醒',
      channelDescription: '睡前冥想回忆提醒',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(
      2,
      '🌙 睡前冥想',
      '睡前冥想回忆时间到了，花10分钟回忆今天学的知识点吧！',
      details,
      payload: 'sleep_reminder',
    );
  }
  
  /// 显示成就解锁通知
  Future<void> showAchievementUnlock(String achievementName) async {
    const androidDetails = AndroidNotificationDetails(
      'achievement',
      '成就解锁',
      channelDescription: '成就解锁通知',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(
      3,
      '🏆 成就解锁',
      '恭喜解锁成就【$achievementName】！',
      details,
      payload: 'achievement',
    );
  }
  
  /// 显示阶段解锁通知
  Future<void> showStageUnlock(String stageName) async {
    const androidDetails = AndroidNotificationDetails(
      'stage_unlock',
      '阶段解锁',
      channelDescription: '学习阶段解锁通知',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(
      4,
      '🔓 阶段解锁',
      '$stageName已解锁，继续加油！',
      details,
      payload: 'stage_unlock',
    );
  }
  
  /// 显示周报通知
  Future<void> showWeeklyReport() async {
    const androidDetails = AndroidNotificationDetails(
      'weekly_report',
      '周报推送',
      channelDescription: '每周学习报告通知',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(
      5,
      '📊 周报生成',
      '本周学习报告已生成，点击查看你的学习数据！',
      details,
      payload: 'weekly_report',
    );
  }
  
  /// 取消所有通知
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
  
  /// 取消指定通知
  Future<void> cancel(int id) async {
    await _notifications.cancel(id);
  }
}