import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'settings_page.dart';
import 'achievement_page.dart';
import 'report_page.dart';

/// 个人中心页面
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    final stats = userProvider.stats;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 用户信息卡片
            _buildUserCard(context, user, stats),
            
            const SizedBox(height: 24),
            
            // 功能列表
            _buildMenuList(context),
          ],
        ),
      ),
    );
  }
  
  Widget _buildUserCard(BuildContext context, dynamic user, dynamic stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 用户头像和昵称
            Row(
              children: [
                // 头像
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A90E2).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Center(
                    child: Text(
                      user?.nickname?.substring(0, 1) ?? '学',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A90E2),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // 用户信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.nickname ?? '学习者',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${user?.grade ?? '初二'} | 物理',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 编辑按钮
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditNicknameDialog(context),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // 学习统计
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn(
                    '学习时长',
                    stats?.getFormattedDuration() ?? '0分钟',
                    Icons.timer,
                  ),
                  _buildStatColumn(
                    '完成遍数',
                    '${stats?.completedPasses ?? 0}遍',
                    Icons.check_circle,
                  ),
                  _buildStatColumn(
                    '总积分',
                    '${stats?.totalPoints ?? 0}分',
                    Icons.star,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4A90E2)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
  
  Widget _buildMenuList(BuildContext context) {
    final menuItems = [
      {
        'icon': Icons.analytics,
        'title': '📈 学习报告',
        'subtitle': '查看本周学习数据',
        'page': const ReportPage(),
      },
      {
        'icon': Icons.emoji_events,
        'title': '🏆 我的成就',
        'subtitle': '已解锁8/24个成就',
        'page': const AchievementPage(),
      },
      {
        'icon': Icons.settings,
        'title': '⚙️ 设置',
        'subtitle': '提醒设置、账号设置',
        'page': const SettingsPage(),
      },
      {
        'icon': Icons.help,
        'title': '❓ 帮助与反馈',
        'subtitle': '使用帮助、问题反馈',
        'page': null,
      },
      {
        'icon': Icons.info,
        'title': '📖 关于我们',
        'subtitle': '版本信息、开发者',
        'page': null,
      },
    ];
    
    return Column(
      children: menuItems.map((item) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Icon(
            item['icon'] as IconData,
            color: const Color(0xFF4A90E2),
          ),
          title: Text(item['title'] as String),
          subtitle: Text(
            item['subtitle'] as String,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
          onTap: () {
            if (item['page'] != null) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => item['page'] as Widget),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('功能开发中...')),
              );
            }
          },
        ),
      )).toList(),
    );
  }
  
  void _showEditNicknameDialog(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final controller = TextEditingController(text: userProvider.user?.nickname ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('修改昵称'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '请输入新昵称',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              userProvider.updateNickname(controller.text);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('昵称已更新')),
              );
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

/// 学习报告页面
class ReportPage extends StatelessWidget {
  const ReportPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('学习报告'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 本周概况
            const Text(
              '📊 本周学习概况',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildReportItem('学习时长', '12小时', Icons.timer),
                        _buildReportItem('完成遍数', '8遍', Icons.check_circle),
                        _buildReportItem('攻克难点', '5个', Icons.lightbulb),
                        _buildReportItem('错题减少', '3题', Icons.trending_down),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // 各阶段用时分布
            const Text(
              '⏱️ 各阶段用时分布',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildStageProgress('理解阶段', 40, const Color(0xFF4A90E2)),
                    const SizedBox(height: 12),
                    _buildStageProgress('记忆阶段', 30, const Color(0xFFF5A623)),
                    const SizedBox(height: 12),
                    _buildStageProgress('应用阶段', 30, const Color(0xFF7ED321)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildReportItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4A90E2)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
  
  Widget _buildStageProgress(String stage, int percent, Color color) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(stage),
        ),
        Expanded(
          flex: 5,
          child: LinearProgressIndicator(
            value: percent / 100,
            backgroundColor: Colors.grey[200],
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text('$percent%', style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

/// 成就页面
class AchievementPage extends StatelessWidget {
  const AchievementPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    final achievements = [
      {'type': 'beginner', 'unlocked': true},
      {'type': 'understanding_master', 'unlocked': true},
      {'type': 'memory_master', 'unlocked': false},
      {'type': 'application_master', 'unlocked': false},
      {'type': 'chapter_master', 'unlocked': true},
      {'type': 'physics_master', 'unlocked': false},
      {'type': 'persistent', 'unlocked': true},
      {'type': 'night_owl', 'unlocked': false},
      {'type': 'error_terminator', 'unlocked': false},
    ];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的成就'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 成就统计
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF4A90E2).withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('已解锁：'),
                Text(
                  '${achievements.where((a) => a['unlocked'] == true).length}/${achievements.length}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A90E2),
                  ),
                ),
                const SizedBox(width: 24),
                const Text('总积分：'),
                const Text(
                  '120分',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF5A623),
                  ),
                ),
              ],
            ),
          ),
          
          // 成就列表
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
              ),
              itemCount: achievements.length,
              itemBuilder: (context, index) {
                final achievement = achievements[index];
                final info = Achievement.getAchievementInfo(achievement['type'] as String);
                final unlocked = achievement['unlocked'] as bool;
                
                return Card(
                  color: unlocked ? null : Colors.grey[100],
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          unlocked ? info['icon'] as String : '🔒',
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          info['name'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: unlocked ? Colors.black : Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${info['points']}分',
                          style: TextStyle(
                            fontSize: 10,
                            color: unlocked ? const Color(0xFFF5A623) : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 设置页面
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final settings = userProvider.settings;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 提醒设置
          const Text(
            '🔔 提醒设置',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('学习提醒'),
                  subtitle: Text(settings?.studyReminderTime ?? '19:00'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('时间选择功能开发中...')),
                    );
                  },
                ),
                ListTile(
                  title: const Text('睡前提醒'),
                  subtitle: Text(settings?.sleepReminderTime ?? '22:00'),
                  trailing: const Icon(Icons.bedtime),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('时间选择功能开发中...')),
                    );
                  },
                ),
                SwitchListTile(
                  title: const Text('周报推送'),
                  subtitle: const Text('每周日推送学习报告'),
                  value: settings?.weeklyReportEnabled ?? true,
                  onChanged: (value) {
                    // TODO: 更新设置
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // 账号设置
          const Text(
            '👤 账号设置',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('退出登录'),
                  trailing: const Icon(Icons.logout),
                  onTap: () => _showLogoutDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              final userProvider = Provider.of<UserProvider>(context, listen: false);
              userProvider.logout();
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }
}