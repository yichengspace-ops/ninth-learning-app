import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chapter.dart';
import '../providers/learning_provider.dart';
import '../providers/user_provider.dart';
import 'pass_pages/pass_1_page.dart';
import 'pass_pages/pass_2_page.dart';
import 'pass_pages/pass_3_page.dart';
import 'pass_pages/pass_4_page.dart';
import 'pass_pages/pass_5_page.dart';

/// 九遍学习流程页
class LearningFlowPage extends StatefulWidget {
  final Chapter chapter;
  
  const LearningFlowPage({super.key, required this.chapter});
  
  @override
  State<LearningFlowPage> createState() => _LearningFlowPageState();
}

class _LearningFlowPageState extends State<LearningFlowPage> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    final learningProvider = Provider.of<LearningProvider>(context, listen: false);
    await learningProvider.loadKnowledgePoints(widget.chapter.id);
    await learningProvider.loadExamples(widget.chapter.id);
  }
  
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    final progress = learningProvider.progressMap[widget.chapter.id];
    final currentPass = progress?.passNumber ?? 1;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('第${widget.chapter.number}章 ${widget.chapter.name}'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 九遍进度标题
            Row(
              children: [
                const Icon(Icons.refresh, color: Color(0xFF4A90E2)),
                const SizedBox(width: 8),
                const Text(
                  '🔄 九遍学习进度',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 理解阶段
            _buildStageSection(
              context,
              '理解阶段',
              [1, 2, 3],
              currentPass,
              learningProvider,
            ),
            
            const SizedBox(height: 16),
            
            // 记忆阶段
            _buildStageSection(
              context,
              '记忆阶段',
              [4, 5],
              currentPass,
              learningProvider,
            ),
            
            const SizedBox(height: 16),
            
            // 应用阶段
            _buildStageSection(
              context,
              '应用阶段',
              [6, 7, 8, 9],
              currentPass,
              learningProvider,
            ),
            
            const SizedBox(height: 24),
            
            // 当前任务
            _buildCurrentTask(context, currentPass, learningProvider),
            
            const SizedBox(height: 24),
            
            // 一张纸预览
            _buildSummaryPreview(context, learningProvider),
            
            const SizedBox(height: 24),
            
            // 开始按钮
            _buildStartButton(context, currentPass, learningProvider),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStageSection(
    BuildContext context,
    String stageName,
    List<int> passes,
    int currentPass,
    LearningProvider provider,
  ) {
    // 判断阶段是否解锁
    bool isUnlocked = true;
    if (stageName == '记忆阶段') {
      isUnlocked = currentPass >= 4;
    } else if (stageName == '应用阶段') {
      isUnlocked = currentPass >= 6;
    }
    
    // 判断阶段是否完成
    bool isCompleted = false;
    if (stageName == '理解阶段') {
      isCompleted = currentPass > 3;
    } else if (stageName == '记忆阶段') {
      isCompleted = currentPass > 5;
    } else if (stageName == '应用阶段') {
      isCompleted = currentPass > 9;
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '【$stageName】',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A90E2),
                  ),
                ),
                if (!isUnlocked) ...[
                  const SizedBox(width: 8),
                  const Text(
                    '🔒 未解锁',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
                if (isCompleted) ...[
                  const SizedBox(width: 8),
                  const Text(
                    '✅ 已完成',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7ED321),
                    ),
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 12),
            
            // 各遍进度
            ...passes.map((pass) => _buildPassRow(
              context,
              pass,
              currentPass,
              isUnlocked,
              provider,
            )),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPassRow(
    BuildContext context,
    int pass,
    int currentPass,
    bool isUnlocked,
    LearningProvider provider,
  ) {
    final isCompleted = pass < currentPass;
    final isCurrent = pass == currentPass;
    final isLocked = !isUnlocked || pass > currentPass;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // 遍数名称
          Expanded(
            child: Text(
              LearningProgress.getPassName(pass),
              style: TextStyle(
                fontSize: 14,
                color: isLocked ? Colors.grey : Colors.black,
              ),
            ),
          ),
          
          // 进度条
          Expanded(
            child: LinearProgressIndicator(
              value: isCompleted ? 1 : (isCurrent ? 0.5 : 0),
              backgroundColor: Colors.grey[200],
              color: isCompleted 
                  ? const Color(0xFF7ED321)
                  : isCurrent 
                      ? const Color(0xFF4A90E2)
                      : Colors.grey[300]!,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // 状态
          Text(
            isCompleted ? '✅ 完成' : isCurrent ? '进行中' : '等待',
            style: TextStyle(
              fontSize: 12,
              color: isCompleted 
                  ? const Color(0xFF7ED321)
                  : isCurrent 
                      ? const Color(0xFF4A90E2)
                      : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCurrentTask(
    BuildContext context,
    int currentPass,
    LearningProvider provider,
  ) {
    return Card(
      color: const Color(0xFF4A90E2).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.play_circle, color: Color(0xFF4A90E2)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '当前任务',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LearningProgress.getPassName(currentPass),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A90E2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSummaryPreview(BuildContext context, LearningProvider provider) {
    if (provider.knowledgePoints.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description, color: Color(0xFFF5A623)),
                const SizedBox(width: 8),
                const Text(
                  '📝 一张纸知识点总结',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 知识点预览
            ...provider.knowledgePoints.take(2).map((kp) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.chapter.number}.${kp.number} ${kp.title}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kp.content.split('\n').first,
                    style: const TextStyle(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )),
            
            // 展开全部按钮
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // TODO: 展开全部
                },
                child: const Text('展开全部'),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStartButton(
    BuildContext context,
    int currentPass,
    LearningProvider provider,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: () => _startPass(context, currentPass),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A90E2),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          '开始第${currentPass}遍学习',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  
  void _startPass(BuildContext context, int pass) {
    Widget targetPage;
    
    switch (pass) {
      case 1:
        targetPage = Pass1Page(chapter: widget.chapter);
        break;
      case 2:
        targetPage = Pass2Page(chapter: widget.chapter);
        break;
      case 3:
        targetPage = Pass3Page(chapter: widget.chapter);
        break;
      case 4:
        targetPage = Pass4Page(chapter: widget.chapter);
        break;
      case 5:
        targetPage = Pass5Page(chapter: widget.chapter);
        break;
      // TODO: 第6-9遍页面
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('该遍数页面开发中...')),
        );
        return;
    }
    
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => targetPage),
    );
  }
}