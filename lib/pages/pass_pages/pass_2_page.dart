import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/chapter.dart';
import '../../providers/learning_provider.dart';
import '../../providers/user_provider.dart';

/// 第2遍：攻克难点页
class Pass2Page extends StatefulWidget {
  final Chapter chapter;
  
  const Pass2Page({super.key, required this.chapter});
  
  @override
  State<Pass2Page> createState() => _Pass2PageState();
}

class _Pass2PageState extends State<Pass2Page> {
  int _currentDifficultyIndex = 0;
  int _elapsedSeconds = 0;
  final List<int> _conqueredPoints = [];
  
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    final markedDifficulties = learningProvider.markedDifficulties;
    final knowledgePoints = learningProvider.knowledgePoints;
    
    // 获取标记的难点知识点
    final difficultPoints = knowledgePoints
        .where((kp) => markedDifficulties.contains(kp.id))
        .toList();
    
    if (difficultPoints.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('第2遍：攻克难点'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉 没有标记的难点！'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  final userProvider = Provider.of<UserProvider>(context, listen: false);
                  learningProvider.completeCurrentPass(userProvider.user!.id);
                  Navigator.of(context).pop();
                },
                child: const Text('进入第3遍'),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('第2遍：攻克难点'),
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
                Text('⏱️ 用时：${_formatTime(_elapsedSeconds)}'),
                Text('难点：${_conqueredPoints.length}/${difficultPoints.length}'),
              ],
            ),
          ),
          
          // 难点列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: difficultPoints.length,
              itemBuilder: (context, index) {
                final point = difficultPoints[index];
                final isConquered = _conqueredPoints.contains(point.id);
                final isCurrent = index == _currentDifficultyIndex;
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: isCurrent 
                      ? const Color(0xFF4A90E2).withOpacity(0.1)
                      : null,
                  child: InkWell(
                    onTap: isConquered ? null : () => _showDifficultyDetail(point),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // 状态图标
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isConquered 
                                  ? const Color(0xFF7ED321)
                                  : Colors.orange,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                isConquered ? '✅' : '❓',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 16),
                          
                          // 知识点信息
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${widget.chapter.number}.${point.number} ${point.title}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isConquered ? '已攻克' : '待攻克',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isConquered 
                                        ? const Color(0xFF7ED321)
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // 开始按钮
                          if (!isConquered) ...[
                            ElevatedButton(
                              onPressed: () => _conquerDifficulty(point.id),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4A90E2),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('攻克'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // 提示
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFF5A623).withOpacity(0.1),
            child: const Center(
              child: Text(
                '💡 提示：仍然只理解，不记忆',
                style: TextStyle(color: Color(0xFFF5A623)),
              ),
            ),
          ),
          
          // 完成按钮
          if (_conqueredPoints.length == difficultPoints.length) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final userProvider = Provider.of<UserProvider>(context, listen: false);
                    learningProvider.completeCurrentPass(userProvider.user!.id);
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('🎉 第2遍完成！进入第3遍搞清结构'),
                        backgroundColor: Color(0xFF7ED321),
                      ),
                    );
                    
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7ED321),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '完成第2遍',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  void _conquerDifficulty(int pointId) {
    setState(() {
      _conqueredPoints.add(pointId);
      if (_currentDifficultyIndex < 
          Provider.of<LearningProvider>(context, listen: false).markedDifficulties.length - 1) {
        _currentDifficultyIndex++;
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ 难点已攻克！'),
        backgroundColor: Color(0xFF7ED321),
        duration: Duration(seconds: 1),
      ),
    );
  }
  
  void _showDifficultyDetail(dynamic point) {
    // TODO: 显示详细讲解
  }
  
  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}