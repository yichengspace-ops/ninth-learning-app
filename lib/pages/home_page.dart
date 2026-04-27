import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/learning_provider.dart';
import '../models/chapter.dart';
import 'learning_flow_page.dart';
import 'profile_page.dart';
import 'error_book_page.dart';

/// 主页
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  
  final List<Widget> _pages = [
    const _HomeContent(),
    const _LearningContent(),
    const ErrorBookPage(),
    const ProfilePage(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        currentIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book),
            label: '学习',
          ),
          NavigationDestination(
            icon: Icon(Icons.error_outline),
            selectedIcon: Icon(Icons.error),
            label: '错题',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}

/// 首页内容
class _HomeContent extends StatelessWidget {
  const _HomeContent();
  
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final learningProvider = Provider.of<LearningProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('第九类深度学习法'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: 通知页面
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 学习进度卡片
            _buildProgressCard(context, learningProvider),
            
            const SizedBox(height: 24),
            
            // 当前课程
            const Text(
              '📚 我的课程',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 课程卡片
            _buildCourseCard(context, learningProvider),
            
            const SizedBox(height: 24),
            
            // 知识点导航
            const Text(
              '📖 知识点导航',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 章节网格
            _buildChapterGrid(context, learningProvider),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProgressCard(BuildContext context, LearningProvider provider) {
    final progress = provider.getTotalProgress();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics, color: Color(0xFF4A90E2)),
                const SizedBox(width: 8),
                const Text(
                  '📊 学习进度',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '初二物理上学期',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress / 100,
                        backgroundColor: Colors.grey[200],
                        color: const Color(0xFF4A90E2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '${progress.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A90E2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCourseCard(BuildContext context, LearningProvider provider) {
    // 找到当前正在学习的章节
    Chapter? currentChapter;
    int currentPass = 1;
    
    for (final chapter in provider.chapters) {
      final progress = provider.progressMap[chapter.id];
      if (progress != null && progress.status == 'in_progress') {
        currentChapter = chapter;
        currentPass = progress.passNumber;
        break;
      }
    }
    
    // 如果没有正在学习的，取第一个未完成的
    if (currentChapter == null && provider.chapters.isNotEmpty) {
      for (final chapter in provider.chapters) {
        if (!provider.isChapterCompleted(chapter.id)) {
          currentChapter = chapter;
          break;
        }
      }
    }
    
    if (currentChapter == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Text('🎉 全部章节已完成！'),
          ),
        ),
      );
    }
    
    return Card(
      child: InkWell(
        onTap: () {
          provider.setCurrentChapter(currentChapter!.id);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LearningFlowPage(chapter: currentChapter!),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF4A90E2).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('⚛️', style: TextStyle(fontSize: 24)),
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '初二物理上学期',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '第${currentChapter.number}章 ${currentChapter.name}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '第${currentPass}遍进行中...',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF4A90E2),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Icon(Icons.arrow_forward_ios, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildChapterGrid(BuildContext context, LearningProvider provider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: provider.chapters.length,
      itemBuilder: (context, index) {
        final chapter = provider.chapters[index];
        final isCompleted = provider.isChapterCompleted(chapter.id);
        final progress = provider.getChapterProgress(chapter.id);
        
        return GestureDetector(
          onTap: () {
            provider.setCurrentChapter(chapter.id);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LearningFlowPage(chapter: chapter),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: isCompleted 
                  ? const Color(0xFF7ED321).withOpacity(0.1)
                  : progress > 0 
                      ? const Color(0xFF4A90E2).withOpacity(0.1)
                      : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isCompleted 
                    ? const Color(0xFF7ED321)
                    : progress > 0 
                        ? const Color(0xFF4A90E2)
                        : Colors.grey[300]!,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '第${chapter.number}章',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  chapter.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isCompleted) ...[
                  const SizedBox(height: 4),
                  const Text('✅', style: TextStyle(fontSize: 12)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 学习内容（九遍流程入口）
class _LearningContent extends StatelessWidget {
  const _LearningContent();
  
  @override
  Widget build(BuildContext context) {
    final learningProvider = Provider.of<LearningProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('九遍学习'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: learningProvider.chapters.length,
        itemBuilder: (context, index) {
          final chapter = learningProvider.chapters[index];
          final progress = learningProvider.progressMap[chapter.id];
          final isCompleted = learningProvider.isChapterCompleted(chapter.id);
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () {
                learningProvider.setCurrentChapter(chapter.id);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LearningFlowPage(chapter: chapter),
                  ),
                );
              },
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
                        color: isCompleted 
                            ? const Color(0xFF7ED321)
                            : const Color(0xFF4A90E2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          isCompleted ? '✅' : '${progress?.passNumber ?? 1}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // 章节信息
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '第${chapter.number}章 ${chapter.name}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isCompleted 
                                ? '已完成全部9遍'
                                : '第${progress?.passNumber ?? 1}遍 ${LearningProgress.getPassName(progress?.passNumber ?? 1)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // 进度条
                    if (!isCompleted) ...[
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 60,
                        child: LinearProgressIndicator(
                          value: (progress?.passNumber ?? 1) / 9,
                          backgroundColor: Colors.grey[200],
                          color: const Color(0xFF4A90E2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                    
                    const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}