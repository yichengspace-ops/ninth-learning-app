import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/chapter.dart';
import '../../providers/learning_provider.dart';
import '../../providers/user_provider.dart';

/// 第4遍：浓缩成纸页
class Pass4Page extends StatefulWidget {
  final Chapter chapter;
  
  const Pass4Page({super.key, required this.chapter});
  
  @override
  State<Pass4Page> createState() => _Pass4PageState();
}

class _Pass4PageState extends State<Pass4Page> {
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    final knowledgePoints = learningProvider.knowledgePoints;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('第4遍：浓缩成纸'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('分享功能开发中...')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 标题
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF4A90E2).withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.description, color: Color(0xFFF5A623)),
                const SizedBox(width: 8),
                Text(
                  '📄 第${widget.chapter.number}章知识点总结（一张纸）',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // 知识点总结内容
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 各知识点总结
                      ...knowledgePoints.map((kp) => _buildKnowledgeSummary(kp)),
                    ],
                  ),
                ),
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
            child: Column(
              children: [
                // 导出按钮
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('PDF导出功能开发中...')),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('导出PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('打印功能开发中...')),
                        );
                      },
                      icon: const Icon(Icons.print),
                      label: const Text('打印'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('分享功能开发中...')),
                        );
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('分享'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // 进入第5遍按钮
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _goToPass5(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '进入第5遍记忆',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildKnowledgeSummary(dynamic kp) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 知识点标题
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF4A90E2).withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${widget.chapter.number}.${kp.number} ${kp.title}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A90E2),
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // 知识点内容（简化版）
          ...kp.content.split('\n').map((line) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Text(
                    line.trim(),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          )),
          
          // 公式标记
          if (kp.title.contains('密度')) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF5A623).withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'ρ = m/V ⭐',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5A623),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  void _goToPass5(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final learningProvider = Provider.of<LearningProvider>(context, listen: false);
    
    learningProvider.completeCurrentPass(userProvider.user!.id);
    
    Navigator.of(context).pop();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('进入第5遍强制记忆'),
        backgroundColor: Color(0xFF4A90E2),
      ),
    );
  }
}