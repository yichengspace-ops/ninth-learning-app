import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/chapter.dart';
import '../../providers/learning_provider.dart';
import '../../providers/user_provider.dart';

/// 第3遍：搞清结构页
class Pass3Page extends StatefulWidget {
  final Chapter chapter;
  
  const Pass3Page({super.key, required this.chapter});
  
  @override
  State<Pass3Page> createState() => _Pass3PageState();
}

class _Pass3PageState extends State<Pass3Page> {
  bool _showMindMap = false;
  
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    final knowledgePoints = learningProvider.knowledgePoints;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('第3遍：搞清结构'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 知识点关系图谱标题
            Row(
              children: [
                const Icon(Icons.account_tree, color: Color(0xFF4A90E2)),
                const SizedBox(width: 8),
                const Text(
                  '🗺️ 知识点关系图谱',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 知识图谱可视化
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Center(
                child: _buildKnowledgeGraph(knowledgePoints),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 关系类型说明
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF4A90E2).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '关系类型：',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text('──→ 从属关系'),
                      SizedBox(width: 24),
                      Text('──→ 前置关系'),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _showMindMap = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('思维导图已生成')),
                      );
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('生成思维导图'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showGapCheck(context),
                    icon: const Icon(Icons.quiz),
                    label: const Text('差缺补漏检测'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF5A623),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 完成按钮
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => _completePass(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7ED321),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  '完成第3遍，进入记忆阶段',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildKnowledgeGraph(List<dynamic> knowledgePoints) {
    if (knowledgePoints.isEmpty) {
      return const Text('暂无知识点数据');
    }
    
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 章节标题
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF4A90E2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '第${widget.chapter.number}章 ${widget.chapter.name}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // 知识点节点
          ...knowledgePoints.map((kp) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF4A90E2)),
                  ),
                  child: Text(
                    '${widget.chapter.number}.${kp.number} ${kp.title}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          )),
          
          const SizedBox(height: 16),
          
          // 关系箭头
          const Text(
            '质量 ──→ 密度 ──→ 应用',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const Text(
            '(前置)   (后继)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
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
            Text('请回忆本章的知识点结构：'),
            SizedBox(height: 16),
            Text('1. 质量的定义是什么？'),
            Text('2. 密度的公式是什么？'),
            Text('3. 如何测量密度？'),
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
  
  void _completePass(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final learningProvider = Provider.of<LearningProvider>(context, listen: false);
    
    learningProvider.completeCurrentPass(userProvider.user!.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 理解阶段完成！记忆阶段已解锁'),
        backgroundColor: Color(0xFF7ED321),
      ),
    );
    
    Navigator.of(context).pop();
  }
}