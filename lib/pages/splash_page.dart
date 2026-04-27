import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/learning_provider.dart';
import 'welcome_page.dart';
import 'home_page.dart';

/// 启动页
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }
  
  Future<void> _initApp() async {
    // 自动登录
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.autoLogin();
    
    // 如果已登录，加载学习数据
    if (userProvider.isLoggedIn) {
      final learningProvider = Provider.of<LearningProvider>(context, listen: false);
      await learningProvider.loadChapters(1); // 初二物理上学期
      await learningProvider.loadProgress(userProvider.user!.id, 1);
    }
    
    // 延迟跳转
    await Future.delayed(const Duration(seconds: 2));
    
    // 跳转到对应页面
    if (userProvider.isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const WelcomePage()),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A90E2),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Text(
                  '📚',
                  style: TextStyle(fontSize: 60),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // App名称
            const Text(
              '第九类深度学习法',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 核心价值
            const Text(
              '2天学完一本书，效率提升8倍',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            
            const SizedBox(height: 48),
            
            // 加载指示器
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            
            const SizedBox(height: 24),
            
            // 版本信息
            Text(
              '版本：MVP v1.0 | 初二物理上学期',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}