import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import 'package:provider/provider.dart';
import '../../models/chapter.dart';
import '../../providers/learning_provider.dart';
import '../../providers/user_provider.dart';

/// 第5遍：强制记忆页
class Pass5Page extends StatefulWidget {
  final Chapter chapter;
  
  const Pass5Page({super.key, required this.chapter});
  
  @override
  State<Pass5Page> createState() => _Pass5PageState();
}

class _Pass5PageState extends State<Pass5Page> {
  int _currentIndex = 0;
  final List<int> _rememberedCards = [];
  final List<int> _notRememberedCards = [];
  bool _sleepReminderSet = true;
  String _sleepReminderTime = '22:00';
  
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    final knowledgePoints = learningProvider.knowledgePoints;
    
    if (knowledgePoints.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('第5遍：强制记忆')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    final currentPoint = knowledgePoints[_currentIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('第5遍：强制记忆'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 进度信息
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '卡片进度：${_currentIndex + 1}/${knowledgePoints.length}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  '已记住：${_rememberedCards.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: const Color(0xFF7ED321),
                  ),
                ),
              ],
            ),
          ),
          
          // 翻转卡片
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FlipCard(
                direction: FlipDirection.HORIZONTAL,
                front: _buildCardFront(currentPoint),
                back: _buildCardBack(currentPoint),
              ),
            ),
          ),
          
          // 操作按钮
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // 没记住
                _buildActionButton(
                  '❌',
                  '没记',
                  Colors.red,
                  () => _markNotRemembered(currentPoint.id),
                ),
                
                // 上一个
                _buildActionButton(
                  '⏮️',
                  '上一个',
                  Colors.grey,
                  _goPrevious,
                ),
                
                // 翻转
                _buildActionButton(
                  '🔄',
                  '翻转',
                  const Color(0xFF4A90E2),
                  () {}, // FlipCard自动处理
                ),
                
                // 下一个
                _buildActionButton(
                  '⏭️',
                  '下一个',
                  Colors.grey,
                  _goNext,
                ),
                
                // 记住了
                _buildActionButton(
                  '✅',
                  '记住了',
                  const Color(0xFF7ED321),
                  () => _markRemembered(currentPoint.id),
                ),
              ],
            ),
          ),
          
          // 睡前提醒
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFF4A90E2).withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bedtime, color: Color(0xFF4A90E2)),
                const SizedBox(width: 8),
                Text(
                  '🌙 睡前提醒：已设置 $_sleepReminderTime',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4A90E2),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _showTimePicker(context),
                  child: const Text('修改'),
                ),
              ],
            ),
          ),
          
          // 其他功能按钮
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showMeditationMode(context),
                  icon: const Icon(Icons.self_improvement),
                  label: const Text('冥想回忆'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showGapCheck(context),
                  icon: const Icon(Icons.quiz),
                  label: const Text('差缺补漏'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5A623),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCardFront(dynamic point) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${point.title}的定义是什么？',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              const Text(
                '👆 点击翻转查看答案',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildCardBack(dynamic point) {
    return Card(
      elevation: 4,
      color: const Color(0xFF7ED321).withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                point.content.split('\n').first,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7ED321),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ...point.content.split('\n').skip(1).map((line) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  line.trim(),
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildActionButton(
    String icon,
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }
  
  void _markRemembered(int pointId) {
    setState(() {
      _rememberedCards.add(pointId);
    });
    _goNext();
  }
  
  void _markNotRemembered(int pointId) {
    setState(() {
      _notRememberedCards.add(pointId);
    });
    _goNext();
  }
  
  void _goNext() {
    final provider = Provider.of<LearningProvider>(context, listen: false);
    if (_currentIndex < provider.knowledgePoints.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _completePass();
    }
  }
  
  void _goPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }
  
  void _completePass() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final learningProvider = Provider.of<LearningProvider>(context, listen: false);
    
    learningProvider.completeCurrentPass(userProvider.user!.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 记忆阶段完成！应用阶段已解锁'),
        backgroundColor: Color(0xFF7ED321),
      ),
    );
    
    Navigator.of(context).pop();
  }
  
  void _showTimePicker(BuildContext context) {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(_sleepReminderTime.split(':')[0]),
        minute: int.parse(_sleepReminderTime.split(':')[1]),
      ),
    ).then((time) {
      if (time != null) {
        setState(() {
          _sleepReminderTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
        });
      }
    });
  }
  
  void _showMeditationMode(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('冥想回忆模式'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('闭上眼睛，回忆今天学习的知识点...'),
            SizedBox(height: 16),
            Text('冥想回忆可以帮助巩固记忆'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('冥想回忆完成')),
              );
            },
            child: const Text('开始冥想'),
          ),
        ],
      ),
    );
  }
  
  void _showGapCheck(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('差缺补漏检测'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('请回忆以下知识点：'),
            SizedBox(height: 16),
            Text('1. 质量的定义'),
            Text('2. 密度的公式'),
            Text('3. 密度的单位'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('差缺补漏检测完成')),
              );
            },
            child: const Text('完成检测'),
          ),
        ],
      ),
    );
  }
}