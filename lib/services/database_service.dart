import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// 数据库服务
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;
  
  DatabaseService._internal();
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ninth_learning.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // 用户表
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phone TEXT UNIQUE NOT NULL,
        nickname TEXT NOT NULL,
        avatar TEXT,
        grade TEXT DEFAULT '初二',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    
    // 用户设置表
    await db.execute('''
      CREATE TABLE user_settings (
        user_id INTEGER PRIMARY KEY,
        notification_enabled INTEGER DEFAULT 1,
        study_reminder_time TEXT DEFAULT '19:00',
        sleep_reminder_time TEXT DEFAULT '22:00',
        weekly_report_enabled INTEGER DEFAULT 1,
        weekly_report_time TEXT DEFAULT '20:00',
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
    
    // 课程表
    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        subject TEXT NOT NULL,
        grade TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    
    // 章节表
    await db.execute('''
      CREATE TABLE chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL,
        number INTEGER NOT NULL,
        name TEXT NOT NULL,
        knowledge_count INTEGER DEFAULT 0,
        example_count INTEGER DEFAULT 0,
        summary TEXT,
        FOREIGN KEY (course_id) REFERENCES courses (id)
      )
    ''');
    
    // 知识点表
    await db.execute('''
      CREATE TABLE knowledge_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        number INTEGER NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        video_url TEXT,
        difficulty INTEGER DEFAULT 3,
        FOREIGN KEY (chapter_id) REFERENCES chapters (id)
      )
    ''');
    
    // 例题表
    await db.execute('''
      CREATE TABLE examples (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        number INTEGER NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        solution TEXT NOT NULL,
        video_url TEXT,
        knowledge_ids TEXT,
        FOREIGN KEY (chapter_id) REFERENCES chapters (id)
      )
    ''');
    
    // 学习进度表
    await db.execute('''
      CREATE TABLE progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        chapter_id INTEGER NOT NULL,
        pass_number INTEGER DEFAULT 1,
        stage TEXT DEFAULT 'understanding',
        status TEXT DEFAULT 'in_progress',
        marked_points TEXT,
        duration INTEGER DEFAULT 0,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (chapter_id) REFERENCES chapters (id)
      )
    ''');
    
    // 错题表
    await db.execute('''
      CREATE TABLE errors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        example_id INTEGER NOT NULL,
        error_type TEXT,
        practice_count INTEGER DEFAULT 0,
        correct_count INTEGER DEFAULT 0,
        status TEXT DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (example_id) REFERENCES examples (id)
      )
    ''');
    
    // 成就表
    await db.execute('''
      CREATE TABLE achievements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        achievement_type TEXT NOT NULL,
        unlocked_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
    
    // 初始化课程数据
    await _initCourseData(db);
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // 版本升级时执行
  }
  
  /// 初始化课程数据
  Future<void> _initCourseData(Database db) async {
    // 插入初二物理上学期课程
    await db.insert('courses', {
      'name': '初二物理上学期',
      'subject': '物理',
      'grade': '初二',
      'description': '人教版初二物理上学期',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // 插入章节
    final chapters = [
      {'number': 1, 'name': '机械运动', 'knowledge_count': 4, 'example_count': 8},
      {'number': 2, 'name': '声现象', 'knowledge_count': 5, 'example_count': 10},
      {'number': 3, 'name': '物态变化', 'knowledge_count': 6, 'example_count': 12},
      {'number': 4, 'name': '光现象', 'knowledge_count': 7, 'example_count': 14},
      {'number': 5, 'name': '透镜及其应用', 'knowledge_count': 5, 'example_count': 10},
      {'number': 6, 'name': '质量与密度', 'knowledge_count': 4, 'example_count': 8},
    ];
    
    for (final chapter in chapters) {
      await db.insert('chapters', {
        'course_id': 1,
        'number': chapter['number'],
        'name': chapter['name'],
        'knowledge_count': chapter['knowledge_count'],
        'example_count': chapter['example_count'],
        'summary': '',
      });
    }
    
    // 插入第六章知识点（示例）
    final knowledgePoints = [
      {
        'chapter_id': 6,
        'number': 1,
        'title': '质量',
        'content': '''定义：物体所含物质的多少叫做质量。
单位：千克(kg)，常用单位还有克(g)、毫克(mg)。
测量：天平是测量质量的常用工具。
特性：质量是物体本身的属性，不随形状、状态、位置的改变而改变。''',
        'difficulty': 2,
      },
      {
        'chapter_id': 6,
        'number': 2,
        'title': '密度',
        'content': '''定义：某种物质单位体积的质量叫做这种物质的密度。
公式：ρ = m/V
单位：kg/m³，常用单位还有g/cm³。
水的密度：1.0×10³ kg/m³ = 1 g/cm³''',
        'difficulty': 3,
      },
      {
        'chapter_id': 6,
        'number': 3,
        'title': '密度的测量',
        'content': '''固体密度的测量：
1. 用天平测量质量m
2. 用量筒测量体积V（排水法）
3. 计算密度ρ = m/V

液体密度的测量：
1. 用天平测量空烧杯质量m₁
2. 倒入液体，测量总质量m₂
3. 液体质量m = m₂ - m₁
4. 用量筒测量液体体积V
5. 计算密度ρ = m/V''',
        'difficulty': 4,
      },
      {
        'chapter_id': 6,
        'number': 4,
        'title': '密度的应用',
        'content': '''1. 鉴别物质：通过测量密度判断物质种类
2. 计算质量：m = ρV
3. 计算体积：V = m/ρ
4. 判断空心实心：比较实际密度与物质密度''',
        'difficulty': 3,
      },
    ];
    
    for (final kp in knowledgePoints) {
      await db.insert('knowledge_points', {
        'chapter_id': kp['chapter_id'],
        'number': kp['number'],
        'title': kp['title'],
        'content': kp['content'],
        'difficulty': kp['difficulty'],
      });
    }
    
    // 插入例题（示例）
    final examples = [
      {
        'chapter_id': 6,
        'number': 1,
        'title': '质量单位换算',
        'content': '一块铁的质量是2.5kg，合多少克？多少毫克？',
        'solution': '''解：1kg = 1000g = 10⁶mg
2.5kg = 2.5 × 1000g = 2500g
2.5kg = 2.5 × 10⁶mg = 2.5×10⁶mg

答：合2500克，2.5×10⁶毫克。''',
        'knowledge_ids': '[1]',
      },
      {
        'chapter_id': 6,
        'number': 2,
        'title': '密度计算',
        'content': '一块金属的质量是81g，体积是30cm³，求这块金属的密度是多少kg/m³？',
        'solution': '''已知：m = 81g = 0.081kg，V = 30cm³ = 30×10⁻⁶m³

求：ρ = ?

解：ρ = m/V = 0.081kg / (30×10⁻⁶m³) = 2.7×10³kg/m³

答：这块金属的密度是2.7×10³kg/m³。''',
        'knowledge_ids': '[2]',
      },
    ];
    
    for (final example in examples) {
      await db.insert('examples', {
        'chapter_id': example['chapter_id'],
        'number': example['number'],
        'title': example['title'],
        'content': example['content'],
        'solution': example['solution'],
        'knowledge_ids': example['knowledge_ids'],
      });
    }
  }
  
  Future<void> init() async {
    await database;
  }
}