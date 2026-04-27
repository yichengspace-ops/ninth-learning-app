import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/chapter.dart';
import '../../providers/learning_provider.dart';
import '../../providers/user_provider.dart';

/// 第1遍：破冰浏览页
class Pass1Page extends StatefulWidget {
  final Chapter chapter;
  
  const Pass1Page({super.key, required this.chapter});
  
  @override
  State<Pass1Page> createState() => _Pass1PageState();
}

class _Pass1PageState extends State<Pass1Page> {
  int _currentIndex = 0;
  int _elapsedSeconds = 0;
  final List<int> _markedPoints = [];
  final List<int> _understoodPoints = [];
  
  @override
  void initState() {
    super.initState();
    _startTimer();
  }
  
  void _startTimer() {
    // 简化的计时器
  }
  
  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  
  void _markAsDifficult() {
    final provider = Provider.of<LearningProvider>(context, listen: false);
    if (provider.knowledgePoints.isNotEmpty && _currentIndex < provider.knowledgePoints.length) {
      final pointId = provider.knowledgePoints[_currentIndex].id;
      if (!_markedPoints.contains(pointId)) {
        _markedPoints.add(pointId);
        provider.markDifficulty(pointId);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已标记为难点'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }
  
  void _markAsUnderstood() {
    final provider = Provider.of<LearningProvider>(context, listen: false);
    if (provider.knowledgePoints.isNotEmpty && _currentIndex < provider.knowledgePoints.length) {
      final pointId = provider.knowledgePoints[_currentIndex].id;
      if (!_understoodPoints.contains(pointId)) {
        _understoodPoints.add(pointId);
      }
      _goNext();
    }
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
        content: Text('🎉 第1遍完成！进入第2遍攻克难点'),
        backgroundColor: Color(0xFF7ED321),
      ),
    );
    
    Navigator.of(context).pop();
  }
  
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    final knowledgePoints = learningProvider.knowledgePoints;
    
    if (knowledgePoints.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('第1遍：破冰浏览'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    final currentPoint = knowledgePoints[_currentIndex];
    final progress = (_currentIndex + 1) / knowledgePoints.length * 100;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('第1遍：破冰浏览'),
        centerTitle: true,
        actions: [
          // 用时显示
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                '⏱️ ${_formatTime(_elapsedSeconds)}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 进度条
          LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: Colors.grey[200],
            color: const Color(0xFF4A90E2),
          ),
          
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              '进度：${progress.toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 视频播放区域（占位）
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_circle, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            '知识点讲解视频',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // 当前知识点标题
                  Text(
                    '当前知识点：${widget.chapter.number}.${currentPoint.number} ${currentPoint.title}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // 知识点内容
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentPoint.content,
                            style: const TextStyle(fontSize: 14, lineHeight: 1.6),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // 理解提示
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '💡 理解提示：',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF5A623),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('• 只理解，不记忆'),
                        Text('• 能懂的快速过'),
                        Text('• 不懂的标记❓跳过'),
                      ],
                    ),
                  ),
                ],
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
                // 标记难点
                _buildActionButton(
                  '❓',
                  '标记',
                  Colors.orange,
                  _markAsDifficult,
                ),
                
                // 上一个
                _buildActionButton(
                  '⏮️',
                  '上一个',
                  Colors.grey,
                  _goPrevious,
                ),
                
                // 下一个
                _buildActionButton(
                  '⏭️',
                  '下一个',
                  Colors.grey,
                  _goNext,
                ),
                
                // 懂了
                _buildActionButton(
                  '✅',
                  '懂了',
                  const Color(0xFF7ED321),
                  _markAsUnderstood,
                ),
              ],
            ),
          ),
          
          // 统计信息
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '已标记难点：${_markedPoints.length}个',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(width: 24),
                Text(
                  '已理解：${_understoodPoints.length}个',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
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
            Text(
              label,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ],
        ),
      ),
    );
  }
}