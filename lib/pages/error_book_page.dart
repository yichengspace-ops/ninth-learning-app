import 'package:flutter/material.dart';

/// 错题本页面
class ErrorBookPage extends StatefulWidget {
  const ErrorBookPage({super.key});
  
  @override
  State<ErrorBookPage> createState() => _ErrorBookPageState();
}

class _ErrorBookPageState extends State<ErrorBookPage> {
  // 模拟错题数据
  final List<Map<String, dynamic>> _errors = [
    {
      'id': 1,
      'title': '密度单位换算',
      'chapter': '第六章',
      'practiceCount': 3,
      'correctCount': 1,
      'status': 'practicing',
    },
    {
      'id': 2,
      'title': '液体密度测量',
      'chapter': '第六章',
      'practiceCount': 2,
      'correctCount': 0,
      'status': 'pending',
    },
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('错题本'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 统计信息
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF4A90E2).withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('待巩固', _errors.where((e) => e['status'] == 'pending').length, Colors.red),
                _buildStatItem('练习中', _errors.where((e) => e['status'] == 'practicing').length, Colors.orange),
                _buildStatItem('已掌握', _errors.where((e) => e['status'] == 'mastered').length, const Color(0xFF7ED321)),
              ],
            ),
          ),
          
          // 错题列表
          Expanded(
            child: _errors.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, size: 64, color: Color(0xFF7ED321)),
                        SizedBox(height: 16),
                        Text('🎉 暂无错题！'),
                        Text('继续保持，加油！'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _errors.length,
                    itemBuilder: (context, index) {
                      final error = _errors[index];
                      return _buildErrorCard(error);
                    },
                  ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
  
  Widget _buildErrorCard(Map<String, dynamic> error) {
    final proficiency = error['practiceCount'] > 0 
        ? (error['correctCount'] / error['practiceCount'] * 100).toStringAsFixed(0)
        : '0';
    
    Color statusColor;
    String statusText;
    
    switch (error['status']) {
      case 'pending':
        statusColor = Colors.red;
        statusText = '待巩固';
        break;
      case 'practicing':
        statusColor = Colors.orange;
        statusText = '练习中';
        break;
      case 'mastered':
        statusColor = const Color(0xFF7ED321);
        statusText = '已掌握';
        break;
      default:
        statusColor = Colors.grey;
        statusText = '未知';
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showErrorDetail(error),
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
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    error['status'] == 'mastered' ? '✅' : '❌',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // 错题信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error['title'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${error['chapter']} | 练习${error['practiceCount']}次 | 正确率$proficiency%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              
              // 状态标签
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _showErrorDetail(Map<String, dynamic> error) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 标题
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        error['title'],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // 练习统计
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('练习次数：${error['practiceCount']}'),
                      Text('正确次数：${error['correctCount']}'),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // 题目内容（占位）
                const Text(
                  '题目内容',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('题目内容加载中...'),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // 练习按钮
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('开始练习...')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('开始练习'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}