import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart' as xl;
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' hide TextDirection;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await NotificationService.instance.init();
  await DatabaseHelper.instance.database;
  await DatabaseHelper.instance.performDailyAutoBackup();
  runApp(const GhareluHisabApp());
}

class AppStrings {
  final bool isUrdu;
  AppStrings(this.isUrdu);

  String get appName => isUrdu ? 'گھریلو حساب' : 'Gharelu Hisab';
  String get home => isUrdu ? 'ہوم' : 'Home';
  String get reports => isUrdu ? 'رپورٹس' : 'Reports';
  String get loans => isUrdu ? 'قرض کھاتہ' : 'Loans';
  String get reminders => isUrdu ? 'ریمائنڈر' : 'Reminders';
  String get settings => isUrdu ? 'سیٹنگز' : 'Settings';

  String get income => isUrdu ? 'آمدنی' : 'Income';
  String get expense => isUrdu ? 'خرچ' : 'Expense';
  String get balance => isUrdu ? 'بچت / بیلنس' : 'Net Balance';
  String get addIncome => isUrdu ? '+ آمدنی لکھیں' : '+ Add Income';
  String get addExpense => isUrdu ? '- خرچ لکھیں' : '- Add Expense';

  String get amount => isUrdu ? 'رقم (روپے)' : 'Amount (PKR)';
  String get mainCategory => isUrdu ? 'مین کیٹیگری' : 'Main Category';
  String get subCategory => isUrdu ? 'ذیلی کیٹیگری' : 'Sub Category';
  String get note => isUrdu ? 'تفصیل / نوٹ (کہاں سے آیا یا خرچ ہوا)' : 'Note / Details';
  String get save => isUrdu ? 'محفوظ کریں' : 'Save';
  String get cancel => isUrdu ? 'منسوخ' : 'Cancel';

  String get manageCategories => isUrdu ? 'کیٹیگریز کی ترتیب' : 'Manage Categories';
  String get createBackup => isUrdu ? 'بیک اپ فائل بنائیں / شیئر کریں' : 'Create & Share Backup';
  String get restoreBackup => isUrdu ? 'بیک اپ فائل سے ڈیٹا واپس لائیں' : 'Restore from Backup File';
  String get exportPdf => isUrdu ? 'PDF رپورٹ' : 'Export PDF';
  String get exportExcel => isUrdu ? 'Excel شیٹ' : 'Export Excel';

  String get darkMode => isUrdu ? 'ڈارک موڈ' : 'Dark Mode';
  String get language => isUrdu ? 'زبان (اردو / English)' : 'Language (Urdu / English)';
  String get securityPin => isUrdu ? 'سیکیورٹی PIN تبدیل کریں' : 'Change Security PIN';

  String get loanGiven => isUrdu ? 'قرض دیا (لینا ہے)' : 'Loan Given';
  String get loanTaken => isUrdu ? 'قرض لیا (دینا ہے)' : 'Loan Taken';
  String get personName => isUrdu ? 'شخص کا نام' : 'Person Name';
  String get addInstallment => isUrdu ? 'قسط / واپسی درج کریں' : 'Add Repayment';
  String get remaining => isUrdu ? 'باقی رقم' : 'Remaining';

  String get reminderTitle => isUrdu ? 'کام کا عنوان' : 'Task Title';
  String get reminderDesc => isUrdu ? 'تفصیل' : 'Description';
  String get priority => isUrdu ? 'اہمیت' : 'Priority';
  String get urgent => isUrdu ? 'ضروری' : 'Urgent';
  String get normal => isUrdu ? 'عام' : 'Normal';
  String get repeat => isUrdu ? 'تکرار' : 'Repeat';
  String get once => isUrdu ? 'ایک بار' : 'Once';
  String get daily => isUrdu ? 'روزانہ' : 'Daily';
  String get weekly => isUrdu ? 'ہفتہ وار' : 'Weekly';
  String get monthly => isUrdu ? 'ماہانہ' : 'Monthly';
  String get yearly => isUrdu ? 'سالانہ' : 'Yearly';
}

class Gradient3DButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final List<Color> colors;
  final VoidCallback onTap;
  final double height;

  const Gradient3DButton({
    super.key,
    required this.label,
    this.icon,
    required this.colors,
    required this.onTap,
    this.height = 50,
  });

  @override
  State<Gradient3DButton> createState() => _Gradient3DButtonState();
}

class _Gradient3DButtonState extends State<Gradient3DButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final shadowColor = widget.colors.last.withOpacity(0.55);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: widget.height,
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.colors,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.2),
          boxShadow: _pressed
              ? [BoxShadow(color: shadowColor, blurRadius: 4, offset: const Offset(0, 2))]
              : [
                  BoxShadow(color: shadowColor, blurRadius: 10, offset: const Offset(0, 6)),
                  BoxShadow(color: widget.colors.last.withOpacity(0.85), blurRadius: 0, offset: const Offset(0, 4)),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Gradient3DCard extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final EdgeInsets padding;

  const Gradient3DCard({
    super.key,
    required this.child,
    this.colors,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColors = colors ??
        (isDark
            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
            : [Colors.white, const Color(0xFFF1F5F9)]);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: cardColors,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors != null
              ? Colors.white.withOpacity(0.25)
              : (isDark ? Colors.white12 : Colors.black.withOpacity(0.06)),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: colors != null
                ? colors!.last.withOpacity(0.35)
                : (isDark ? Colors.black54 : Colors.blueGrey.withOpacity(0.15)),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
  }

  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String repeat,
  }) async {
    final now = DateTime.now();

    final fiveMinBefore = scheduledTime.subtract(const Duration(minutes: 5));
    if (fiveMinBefore.isAfter(now)) {
      await _zonedSchedule(id * 10 + 1, '⏰ 5 منٹ باقی: $title', body, fiveMinBefore, repeat);
    }

    final oneDayBefore = scheduledTime.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(now)) {
      await _zonedSchedule(id * 10 + 2, '📅 کل کا کام: $title', body, oneDayBefore, 'once');
    }

    if (scheduledTime.isAfter(now)) {
      await _zonedSchedule(id * 10 + 3, '🔔 وقت ہوگیا: $title', body, scheduledTime, repeat);
    }
  }

  Future<void> _zonedSchedule(int id, String title, String body, DateTime dt, String repeat) async {
    try {
      final tzTime = tz.TZDateTime.from(dt, tz.local);
      DateTimeComponents? matchComponent;
      if (repeat == 'daily') matchComponent = DateTimeComponents.time;
      if (repeat == 'weekly') matchComponent = DateTimeComponents.dayOfWeekAndTime;
      if (repeat == 'monthly') matchComponent = DateTimeComponents.dayOfMonthAndTime;
      if (repeat == 'yearly') matchComponent = DateTimeComponents.dateAndTime;

      await _plugin.zonedSchedule(
        id,
        title,
        body.isEmpty ? 'گھریلو حساب ریمائنڈر' : body,
        tzTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'gharelu_reminders_v1',
            'Gharelu Reminders',
            channelDescription: 'Household task reminders',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchComponent,
      );
    } catch (_) {}
  }

  Future<void> cancelReminder(int id) async {
    await _plugin.cancel(id * 10 + 1);
    await _plugin.cancel(id * 10 + 2);
    await _plugin.cancel(id * 10 + 3);
  }
}

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gharelu_hisab_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE main_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sub_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        main_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY (main_id) REFERENCES main_categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        main_cat_id INTEGER NOT NULL,
        sub_cat_id INTEGER,
        note TEXT,
        date_time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE loans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        person_name TEXT NOT NULL,
        total_amount REAL NOT NULL,
        paid_amount REAL NOT NULL DEFAULT 0,
        note TEXT,
        date_time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE loan_installments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        loan_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        date_time TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        date_time TEXT NOT NULL,
        priority TEXT NOT NULL,
        repeat_type TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _seedDefaultCategories(db);
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final incomeCats = ['مدرسہ', 'اکیڈمی', 'دیگر'];
    for (final name in incomeCats) {
      final id = await db.insert('main_categories', {'name': name, 'type': 'income'});
      await db.insert('sub_categories', {'main_id': id, 'name': name});
    }

    final Map<String, List<String>> expenseStructure = {
      'ذاتی خرچ': ['بائیک اور پیٹرول', 'ضروریات', 'چائے + کھانا'],
      'پہلا گھر (Home 1)': ['کچن', 'کمیٹی', 'امی', 'ابو', 'بھائی بہن و دیگر'],
      'دوسرا گھر (Home 2)': ['راشن و کچن', 'پھل', 'باہر کا کھانا', 'گھر کا سامان و مرمت'],
      'بیوی بچے & فیملی': ['بیوی کے اخراجات', 'اجود ایجوکیشن', 'کپڑے و دیگر ضروریات', 'چیزیں (ٹافیاں)', 'باہر کھانا'],
      'اکیڈمی': ['اشتہار چلانا', 'زوم سبسکرپشن', 'دیگر اخراجات'],
      'بلز اور پیکیجز': ['بجلی کا بل', 'گیس کا بل', 'پانی کا بل', 'انٹرنیٹ و وائی فائی', 'موبائل پیکیج'],
      'صحت اور علاج': ['ڈاکٹر فیس', 'دوائیاں'],
      'دیگر': ['صدقہ زکوٰۃ', 'سالانہ خرچ', 'متفرق'],
    };

    for (final entry in expenseStructure.entries) {
      final mainId = await db.insert('main_categories', {'name': entry.key, 'type': 'expense'});
      for (final sub in entry.value) {
        await db.insert('sub_categories', {'main_id': mainId, 'name': sub});
      }
    }
  }

  Future<String> exportJsonBackup() async {
    final db = await database;
    final data = {
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'main_categories': await db.query('main_categories'),
      'sub_categories': await db.query('sub_categories'),
      'transactions': await db.query('transactions'),
      'loans': await db.query('loans'),
      'loan_installments': await db.query('loan_installments'),
      'reminders': await db.query('reminders'),
    };
    return jsonEncode(data);
  }

  Future<void> restoreJsonBackup(String jsonStr) async {
    final Map<String, dynamic> data = jsonDecode(jsonStr);
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('sub_categories');
      await txn.delete('main_categories');
      await txn.delete('transactions');
      await txn.delete('loans');
      await txn.delete('loan_installments');
      await txn.delete('reminders');

      for (var row in (data['main_categories'] as List)) {
        await txn.insert('main_categories', Map<String, dynamic>.from(row));
      }
      for (var row in (data['sub_categories'] as List)) {
        await txn.insert('sub_categories', Map<String, dynamic>.from(row));
      }
      for (var row in (data['transactions'] as List)) {
        await txn.insert('transactions', Map<String, dynamic>.from(row));
      }
      for (var row in (data['loans'] as List)) {
        await txn.insert('loans', Map<String, dynamic>.from(row));
      }
      for (var row in (data['loan_installments'] as List)) {
        await txn.insert('loan_installments', Map<String, dynamic>.from(row));
      }
      for (var row in (data['reminders'] as List)) {
        await txn.insert('reminders', Map<String, dynamic>.from(row));
      }
    });
  }

  Future<void> performDailyAutoBackup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final lastBackup = prefs.getString('last_auto_backup');
      if (lastBackup == today) return;

      final dir = await getApplicationDocumentsDirectory();
      final backupFolder = Directory('${dir.path}/GhareluHisab_AutoBackups');
      if (!await backupFolder.exists()) {
        await backupFolder.create(recursive: true);
      }
      final file = File('${backupFolder.path}/backup_$today.json');
      final jsonStr = await exportJsonBackup();
      await file.writeAsString(jsonStr);
      await prefs.setString('last_auto_backup', today);
    } catch (_) {}
  }
}

class GhareluHisabApp extends StatefulWidget {
  const GhareluHisabApp({super.key});

  @override
  State<GhareluHisabApp> createState() => _GhareluHisabAppState();
}

class _GhareluHisabAppState extends State<GhareluHisabApp> {
  bool _isDark = false;
  bool _isUrdu = true;
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDark = prefs.getBool('is_dark') ?? false;
      _isUrdu = prefs.getBool('is_urdu') ?? true;
    });
  }

  void _toggleTheme(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark', val);
    setState(() => _isDark = val);
  }

  void _toggleLanguage(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_urdu', val);
    setState(() => _isUrdu = val);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_isUrdu);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: strings.appName,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF0D9488),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF14B8A6),
        scaffoldBackgroundColor: const Color(0xFF0B1120),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: _unlocked
          ? MainDashboardShell(
              strings: strings,
              isDark: _isDark,
              isUrdu: _isUrdu,
              onToggleTheme: _toggleTheme,
              onToggleLang: _toggleLanguage,
            )
          : PinLockScreen(
              strings: strings,
              onUnlocked: () => setState(() => _unlocked = true),
            ),
    );
  }
}

class PinLockScreen extends StatefulWidget {
  final AppStrings strings;
  final VoidCallback onUnlocked;
  const PinLockScreen({super.key, required this.strings, required this.onUnlocked});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _enteredPin = '';
  String _savedPin = '1234';
  bool _isSettingNew = false;
  bool _bioEnabled = true;
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _initSecurity();
  }

  Future<void> _initSecurity() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('app_pin');
    _bioEnabled = prefs.getBool('bio_enabled') ?? true;
    if (pin == null) {
      setState(() => _isSettingNew = true);
    } else {
      setState(() => _savedPin = pin);
      if (_bioEnabled) _tryBiometric();
    }
  }

  Future<void> _tryBiometric() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (canCheck) {
        final didAuth = await _auth.authenticate(
          localizedReason: widget.strings.isUrdu ? 'ایپ کھولنے کے لیے فنگر پرنٹ لگائیں' : 'Authenticate to unlock Gharelu Hisab',
          options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
        );
        if (didAuth) widget.onUnlocked();
      }
    } catch (_) {}
  }

  void _onDigit(String d) async {
    if (_enteredPin.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() => _enteredPin += d);

    if (_enteredPin.length == 4) {
      if (_isSettingNew) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('app_pin', _enteredPin);
        widget.onUnlocked();
      } else {
        if (_enteredPin == _savedPin) {
          widget.onUnlocked();
        } else {
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.strings.isUrdu ? 'غلط PIN! دوبارہ کوشش کریں' : 'Incorrect PIN! Try again')),
          );
          setState(() => _enteredPin = '');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F766E), Color(0xFF1E3A8A), Color(0xFF312E81)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF2DD4BF), Color(0xFF0284C7)]),
                  boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 8))],
                ),
                child: const Icon(Icons.account_balance_wallet_rounded, size: 52, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                widget.strings.appName,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                _isSettingNew
                    ? (widget.strings.isUrdu ? 'نیا 4 ہندسوں کا PIN سیٹ کریں' : 'Set a new 4-digit PIN')
                    : (widget.strings.isUrdu ? 'اپنا 4 ہندسوں کا PIN درج کریں' : 'Enter your 4-digit PIN'),
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _enteredPin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? const Color(0xFF34D399) : Colors.white24,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    for (var row in [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                      ['BIO', '0', 'DEL']
                    ])
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: row.map((key) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(40),
                              onTap: () {
                                if (key == 'DEL') {
                                  if (_enteredPin.isNotEmpty) {
                                    setState(() => _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1));
                                  }
                                } else if (key == 'BIO') {
                                  _tryBiometric();
                                } else {
                                  _onDigit(key);
                                }
                              },
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [Colors.white.withOpacity(0.22), Colors.white.withOpacity(0.08)],
                                  ),
                                  border: Border.all(color: Colors.white30),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))],
                                ),
                                child: Center(
                                  child: key == 'DEL'
                                      ? const Icon(Icons.backspace_outlined, color: Colors.white)
                                      : key == 'BIO'
                                          ? const Icon(Icons.fingerprint, color: Color(0xFF34D399), size: 32)
                                          : Text(key, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainDashboardShell extends StatefulWidget {
  final AppStrings strings;
  final bool isDark;
  final bool isUrdu;
  final ValueChanged<bool> onToggleTheme;
  final ValueChanged<bool> onToggleLang;

  const MainDashboardShell({
    super.key,
    required this.strings,
    required this.isDark,
    required this.isUrdu,
    required this.onToggleTheme,
    required this.onToggleLang,
  });

  @override
  State<MainDashboardShell> createState() => _MainDashboardShellState();
}

class _MainDashboardShellState extends State<MainDashboardShell> {
  int _index = 0;
  int _refreshKey = 0;

  void _refreshAll() => setState(() => _refreshKey++);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(key: ValueKey('home_$_refreshKey'), strings: widget.strings, onDataChanged: _refreshAll),
      ReportsScreen(key: ValueKey('rep_$_refreshKey'), strings: widget.strings),
      LoansScreen(key: ValueKey('loan_$_refreshKey'), strings: widget.strings),
      RemindersScreen(key: ValueKey('rem_$_refreshKey'), strings: widget.strings),
      SettingsScreen(
        strings: widget.strings,
        isDark: widget.isDark,
        isUrdu: widget.isUrdu,
        onToggleTheme: widget.onToggleTheme,
        onToggleLang: widget.onToggleLang,
        onDataRestored: _refreshAll,
      ),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.dashboard_rounded), label: widget.strings.home),
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: widget.strings.reports),
          NavigationDestination(icon: const Icon(Icons.handshake_rounded), label: widget.strings.loans),
          NavigationDestination(icon: const Icon(Icons.notifications_active_rounded), label: widget.strings.reminders),
          NavigationDestination(icon: const Icon(Icons.settings_rounded), label: widget.strings.settings),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final AppStrings strings;
  final VoidCallback onDataChanged;
  const HomeScreen({super.key, required this.strings, required this.onDataChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _monthIncome = 0;
  double _monthExpense = 0;
  List<Map<String, dynamic>> _recentTx = [];
  List<Map<String, dynamic>> _upcomingReminders = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final db = await DatabaseHelper.instance.database;
    final ym = DateFormat('yyyy-MM').format(DateTime.now());

    final txs = await db.rawQuery('''
      SELECT t.*, m.name as main_name, s.name as sub_name
      FROM transactions t
      LEFT JOIN main_categories m ON t.main_cat_id = m.id
      LEFT JOIN sub_categories s ON t.sub_cat_id = s.id
      ORDER BY t.date_time DESC
    ''');

    double inc = 0;
    double exp = 0;
    for (var row in txs) {
      if ((row['date_time'] as String).startsWith(ym)) {
        if (row['type'] == 'income') {
          inc += (row['amount'] as num).toDouble();
        } else {
          exp += (row['amount'] as num).toDouble();
        }
      }
    }

    final rems = await db.query(
      'reminders',
      where: 'is_completed = 0',
      orderBy: 'date_time ASC',
      limit: 3,
    );

    if (mounted) {
      setState(() {
        _monthIncome = inc;
        _monthExpense = exp;
        _recentTx = txs.take(15).toList();
        _upcomingReminders = rems;
      });
    }
  }

  void _openAddTransaction(String type) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionSheet(strings: widget.strings, type: type),
    );
    _loadDashboard();
    widget.onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');
    final bal = _monthIncome - _monthExpense;
    final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 105,
          floating: true,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(widget.strings.appName, style: const TextStyle(fontWeight: FontWeight.bold)),
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0369A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Gradient3DCard(
                colors: const [Color(0xFF0D9488), Color(0xFF0284C7), Color(0xFF1D4ED8)],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(monthLabel, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                          child: const Text('PKR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.strings.balance}: ${fmt.format(bal)}',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(14)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.strings.income, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text('+ ${fmt.format(_monthIncome)}', style: const TextStyle(color: Color(0xFF6EE7B7), fontWeight: FontWeight.bold, fontSize: 17)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(14)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.strings.expense, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text('- ${fmt.format(_monthExpense)}', style: const TextStyle(color: Color(0xFFFCA5A5), fontWeight: FontWeight.bold, fontSize: 17)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Gradient3DButton(
                      label: widget.strings.addIncome,
                      icon: Icons.arrow_downward_rounded,
                      colors: const [Color(0xFF10B981), Color(0xFF047857)],
                      onTap: () => _openAddTransaction('income'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Gradient3DButton(
                      label: widget.strings.addExpense,
                      icon: Icons.arrow_upward_rounded,
                      colors: const [Color(0xFFF43F5E), Color(0xFFBE123C)],
                      onTap: () => _openAddTransaction('expense'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_upcomingReminders.isNotEmpty) ...[
                Text(
                  widget.strings.isUrdu ? 'آنے والے اہم کام (ریمائنڈر)' : 'Upcoming Reminders',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._upcomingReminders.map((r) {
                  final dt = DateTime.parse(r['date_time'] as String);
                  final isUrgent = r['priority'] == 'urgent';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Gradient3DCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            isUrgent ? Icons.priority_high_rounded : Icons.alarm_rounded,
                            color: isUrgent ? Colors.red : Colors.teal,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(DateFormat('dd MMM yyyy • hh:mm a').format(dt), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
              Text(
                widget.strings.isUrdu ? 'حالیہ آمد و خرچ' : 'Recent Transactions',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_recentTx.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(widget.strings.isUrdu ? 'ابھی تک کوئی اندراج نہیں کیا گیا' : 'No transactions recorded yet'),
                  ),
                )
              else
                ..._recentTx.map((tx) {
                  final isInc = tx['type'] == 'income';
                  final dt = DateTime.parse(tx['date_time'] as String);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Gradient3DCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isInc
                                    ? [const Color(0xFF10B981), const Color(0xFF059669)]
                                    : [const Color(0xFFF43F5E), const Color(0xFFE11D48)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(isInc ? Icons.add : Icons.remove, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${tx['main_name'] ?? ''} › ${tx['sub_name'] ?? ''}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                if ((tx['note'] as String?)?.isNotEmpty == true)
                                  Text(tx['note'] as String, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                Text(DateFormat('dd MMM yyyy, hh:mm a').format(dt), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isInc ? '+' : '-'} ${fmt.format(tx['amount'])}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isInc ? Colors.green : Colors.redAccent,
                                ),
                              ),
                              InkWell(
                                onTap: () async {
                                  final db = await DatabaseHelper.instance.database;
                                  await db.delete('transactions', where: 'id = ?', whereArgs: [tx['id']]);
                                  _loadDashboard();
                                },
                                child: const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ]),
          ),
        ),
      ],
    );
  }
}

class AddTransactionSheet extends StatefulWidget {
  final AppStrings strings;
  final String type;
  const AddTransactionSheet({super.key, required this.strings, required this.type});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  List<Map<String, dynamic>> _mains = [];
  List<Map<String, dynamic>> _subs = [];
  int? _selectedMainId;
  int? _selectedSubId;
  DateTime _selectedDateTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadMains();
  }

  Future<void> _loadMains() async {
    final db = await DatabaseHelper.instance.database;
    final mains = await db.query('main_categories', where: 'type = ?', whereArgs: [widget.type]);
    if (mains.isNotEmpty) {
      _selectedMainId = mains.first['id'] as int;
      await _loadSubs(_selectedMainId!);
    }
    if (mounted) setState(() => _mains = mains);
  }

  Future<void> _loadSubs(int mainId) async {
    final db = await DatabaseHelper.instance.database;
    final subs = await db.query('sub_categories', where: 'main_id = ?', whereArgs: [mainId]);
    setState(() {
      _subs = subs;
      _selectedSubId = subs.isNotEmpty ? subs.first['id'] as int : null;
    });
  }

  Future<void> _save() async {
    final amt = double.tryParse(_amountCtrl.text.trim());
    if (amt == null || amt <= 0 || _selectedMainId == null) return;

    final db = await DatabaseHelper.instance.database;
    await db.insert('transactions', {
      'type': widget.type,
      'amount': amt,
      'main_cat_id': _selectedMainId,
      'sub_cat_id': _selectedSubId,
      'note': _noteCtrl.text.trim(),
      'date_time': _selectedDateTime.toIso8601String(),
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isInc = widget.type == 'income';
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isInc ? widget.strings.addIncome : widget.strings.addExpense,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isInc ? Colors.green : Colors.redAccent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: widget.strings.amount,
                prefixIcon: const Icon(Icons.payments_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _selectedMainId,
              decoration: InputDecoration(
                labelText: widget.strings.mainCategory,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              items: _mains
                  .map((m) => DropdownMenuItem<int>(value: m['id'] as int, child: Text(m['name'] as String)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedMainId = val);
                  _loadSubs(val);
                }
              },
            ),
            if (_subs.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _selectedSubId,
                decoration: InputDecoration(
                  labelText: widget.strings.subCategory,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                items: _subs
                    .map((s) => DropdownMenuItem<int>(value: s['id'] as int, child: Text(s['name'] as String)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedSubId = val),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                labelText: widget.strings.note,
                prefixIcon: const Icon(Icons.edit_note_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(DateFormat('dd MMM yyyy').format(_selectedDateTime)),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _selectedDateTime,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) {
                        setState(() {
                          _selectedDateTime = DateTime(d.year, d.month, d.day, _selectedDateTime.hour, _selectedDateTime.minute);
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(DateFormat('hh:mm a').format(_selectedDateTime)),
                    onPressed: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
                      );
                      if (t != null) {
                        setState(() {
                          _selectedDateTime = DateTime(_selectedDateTime.year, _selectedDateTime.month, _selectedDateTime.day, t.hour, t.minute);
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Gradient3DButton(
              label: widget.strings.save,
              icon: Icons.check_circle_rounded,
              colors: isInc ? const [Color(0xFF10B981), Color(0xFF047857)] : const [Color(0xFFF43F5E), Color(0xFFBE123C)],
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class ReportsScreen extends StatefulWidget {
  final AppStrings strings;
  const ReportsScreen({super.key, required this.strings});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTimeRange _range = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month, 1),
    end: DateTime.now(),
  );
  List<Map<String, dynamic>> _filteredTx = [];
  Map<String, double> _mainTotals = {};
  Map<String, Map<String, double>> _subBreakdown = {};

  List<Map<String, dynamic>> _allExpenseMains = [];
  List<Map<String, dynamic>> _allExpenseSubs = [];
  int? _compMainId;
  int? _compSubId;
  List<MapEntry<String, double>> _monthlyComparison = [];

  @override
  void initState() {
    super.initState();
    _initReports();
  }

  Future<void> _initReports() async {
    final db = await DatabaseHelper.instance.database;
    _allExpenseMains = await db.query('main_categories', where: 'type = ?', whereArgs: ['expense']);
    if (_allExpenseMains.isNotEmpty) {
      _compMainId = _allExpenseMains.first['id'] as int;
      await _loadCompSubs(_compMainId!);
    }
    await _runFilter();
    await _runComparison();
  }

  Future<void> _loadCompSubs(int mainId) async {
    final db = await DatabaseHelper.instance.database;
    final subs = await db.query('sub_categories', where: 'main_id = ?', whereArgs: [mainId]);
    setState(() {
      _allExpenseSubs = subs;
      _compSubId = null;
    });
  }

  Future<void> _runFilter() async {
    final db = await DatabaseHelper.instance.database;
    final startStr = DateTime(_range.start.year, _range.start.month, _range.start.day).toIso8601String();
    final endStr = DateTime(_range.end.year, _range.end.month, _range.end.day, 23, 59, 59).toIso8601String();

    final rows = await db.rawQuery('''
      SELECT t.*, m.name as main_name, s.name as sub_name
      FROM transactions t
      LEFT JOIN main_categories m ON t.main_cat_id = m.id
      LEFT JOIN sub_categories s ON t.sub_cat_id = s.id
      WHERE t.date_time >= ? AND t.date_time <= ?
      ORDER BY t.date_time DESC
    ''', [startStr, endStr]);

    final Map<String, double> mTotals = {};
    final Map<String, Map<String, double>> sBreak = {};

    for (var r in rows) {
      if (r['type'] == 'expense') {
        final mName = (r['main_name'] as String?) ?? 'Other';
        final sName = (r['sub_name'] as String?) ?? 'General';
        final amt = (r['amount'] as num).toDouble();
        mTotals[mName] = (mTotals[mName] ?? 0) + amt;
        sBreak.putIfAbsent(mName, () => {});
        sBreak[mName]![sName] = (sBreak[mName]![sName] ?? 0) + amt;
      }
    }

    setState(() {
      _filteredTx = rows;
      _mainTotals = mTotals;
      _subBreakdown = sBreak;
    });
  }

  Future<void> _runComparison() async {
    if (_compMainId == null) return;
    final db = await DatabaseHelper.instance.database;
    final now = DateTime.now();
    final List<MapEntry<String, double>> results = [];

    for (int i = 3; i >= 0; i--) {
      final dt = DateTime(now.year, now.month - i, 1);
      final ym = DateFormat('yyyy-MM').format(dt);
      final label = DateFormat('MMM yy').format(dt);

      String sql = "SELECT SUM(amount) as total FROM transactions WHERE type='expense' AND date_time LIKE ? AND main_cat_id = ?";
      List<dynamic> args = ['$ym%', _compMainId];
      if (_compSubId != null) {
        sql += " AND sub_cat_id = ?";
        args.add(_compSubId);
      }
      final res = await db.rawQuery(sql, args);
      final total = (res.first['total'] as num?)?.toDouble() ?? 0.0;
      results.add(MapEntry(label, total));
    }
    setState(() => _monthlyComparison = results);
  }

  Future<void> _exportPdf() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(level: 0, child: pw.Text('Gharelu Hisab - Financial Report')),
          pw.Text('Period: ${DateFormat('dd MMM yyyy').format(_range.start)} - ${DateFormat('dd MMM yyyy').format(_range.end)}'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Type', 'Main Category', 'Sub Category', 'Amount', 'Note'],
            data: _filteredTx.map((t) {
              return [
                DateFormat('dd-MM-yyyy').format(DateTime.parse(t['date_time'] as String)),
                t['type'].toString().toUpperCase(),
                t['main_name'] ?? '',
                t['sub_name'] ?? '',
                t['amount'].toString(),
                t['note'] ?? '',
              ];
            }).toList(),
          ),
        ],
      ),
    );
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Gharelu_Hisab_Report.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([XFile(file.path)], text: 'Gharelu Hisab PDF Report');
  }

  Future<void> _exportExcel() async {
    final excel = xl.Excel.createExcel();
    final sheet = excel['Report'];
    sheet.appendRow([
      xl.TextCellValue('Date'),
      xl.TextCellValue('Type'),
      xl.TextCellValue('Main Category'),
      xl.TextCellValue('Sub Category'),
      xl.TextCellValue('Amount'),
      xl.TextCellValue('Note'),
    ]);
    for (var t in _filteredTx) {
      sheet.appendRow([
        xl.TextCellValue(DateFormat('dd-MM-yyyy HH:mm').format(DateTime.parse(t['date_time'] as String))),
        xl.TextCellValue(t['type'].toString()),
        xl.TextCellValue((t['main_name'] ?? '').toString()),
        xl.TextCellValue((t['sub_name'] ?? '').toString()),
        xl.DoubleCellValue((t['amount'] as num).toDouble()),
        xl.TextCellValue((t['note'] ?? '').toString()),
      ]);
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Gharelu_Hisab_Report.xlsx');
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Gharelu Hisab Excel Report');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');
    double totalInc = 0, totalExp = 0;
    for (var t in _filteredTx) {
      if (t['type'] == 'income') totalInc += (t['amount'] as num).toDouble();
      if (t['type'] == 'expense') totalExp += (t['amount'] as num).toDouble();
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.strings.reports)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Gradient3DCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text('${DateFormat('dd MMM').format(_range.start)} - ${DateFormat('dd MMM yy').format(_range.end)}'),
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            initialDateRange: _range,
                          );
                          if (picked != null) {
                            setState(() => _range = picked);
                            _runFilter();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.today),
                      label: Text(widget.strings.isUrdu ? 'ایک دن' : '1 Day'),
                      onPressed: () async {
                        final day = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (day != null) {
                          setState(() => _range = DateTimeRange(start: day, end: day));
                          _runFilter();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(widget.strings.income, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(fmt.format(totalInc), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
                      ],
                    ),
                    Column(
                      children: [
                        Text(widget.strings.expense, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(fmt.format(totalExp), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 16)),
                      ],
                    ),
                    Column(
                      children: [
                        Text(widget.strings.balance, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        Text(fmt.format(totalInc - totalExp), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Gradient3DButton(
                        label: widget.strings.exportPdf,
                        icon: Icons.picture_as_pdf,
                        height: 42,
                        colors: const [Color(0xFFEF4444), Color(0xFFB91C1C)],
                        onTap: _exportPdf,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Gradient3DButton(
                        label: widget.strings.exportExcel,
                        icon: Icons.table_chart,
                        height: 42,
                        colors: const [Color(0xFF10B981), Color(0xFF047857)],
                        onTap: _exportExcel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.strings.isUrdu ? 'مین اور ذیلی کیٹیگری کی تفصیل' : 'Main & Sub-Category Breakdown',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_mainTotals.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(widget.strings.isUrdu ? 'اس دورانیے میں کوئی خرچ نہیں ملا' : 'No expenses in selected range'),
            )
          else
            ..._mainTotals.entries.map((entry) {
              final subs = _subBreakdown[entry.key] ?? {};
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Gradient3DCard(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Text(
                      fmt.format(entry.value),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 15),
                    ),
                    children: subs.entries.map((s) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.subdirectory_arrow_left, size: 18, color: Colors.teal),
                        title: Text(s.key),
                        trailing: Text(fmt.format(s.value), style: const TextStyle(fontWeight: FontWeight.w600)),
                      );
                    }).toList(),
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          Text(
            widget.strings.isUrdu ? 'مہینوں کا تقابلی جائزہ (پچھلے 4 مہینے)' : '4-Month Category Comparison',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Gradient3DCard(
            child: Column(
              children: [
                DropdownButtonFormField<int>(
                  value: _compMainId,
                  decoration: InputDecoration(labelText: widget.strings.mainCategory),
                  items: _allExpenseMains
                      .map((m) => DropdownMenuItem<int>(value: m['id'] as int, child: Text(m['name'] as String)))
                      .toList(),
                  onChanged: (v) async {
                    if (v != null) {
                      setState(() => _compMainId = v);
                      await _loadCompSubs(v);
                      await _runComparison();
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int?>(
                  value: _compSubId,
                  decoration: InputDecoration(labelText: widget.strings.subCategory),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(widget.strings.isUrdu ? 'پوری مین کیٹیگری (کل)' : 'All Sub-Categories (Total)'),
                    ),
                    ..._allExpenseSubs.map((s) => DropdownMenuItem<int?>(value: s['id'] as int, child: Text(s['name'] as String))),
                  ],
                  onChanged: (v) async {
                    setState(() => _compSubId = v);
                    await _runComparison();
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 190,
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              final idx = val.toInt();
                              if (idx < 0 || idx >= _monthlyComparison.length) return const SizedBox();
                              return Text(_monthlyComparison[idx].key, style: const TextStyle(fontSize: 11));
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(_monthlyComparison.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: _monthlyComparison[i].value,
                              width: 24,
                              borderRadius: BorderRadius.circular(8),
                              gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)]),
                            ),
                          ],
                        );
                      }),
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
}

class LoansScreen extends StatefulWidget {
  final AppStrings strings;
  const LoansScreen({super.key, required this.strings});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  List<Map<String, dynamic>> _loans = [];

  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('loans', orderBy: 'date_time DESC');
    setState(() => _loans = rows);
  }

  void _addLoanDialog() {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String type = 'given';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(widget.strings.loans),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'given', label: Text(widget.strings.isUrdu ? 'قرض دیا' : 'Given')),
                    ButtonSegment(value: 'taken', label: Text(widget.strings.isUrdu ? 'قرض لیا' : 'Taken')),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => setS(() => type = s.first),
                ),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: InputDecoration(labelText: widget.strings.personName)),
                TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: widget.strings.amount),
                ),
                TextField(controller: noteCtrl, decoration: InputDecoration(labelText: widget.strings.note)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(widget.strings.cancel)),
            ElevatedButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (nameCtrl.text.trim().isEmpty || amt <= 0) return;
                final db = await DatabaseHelper.instance.database;
                await db.insert('loans', {
                  'type': type,
                  'person_name': nameCtrl.text.trim(),
                  'total_amount': amt,
                  'paid_amount': 0,
                  'note': noteCtrl.text.trim(),
                  'date_time': DateTime.now().toIso8601String(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _loadLoans();
              },
              child: Text(widget.strings.save),
            ),
          ],
        ),
      ),
    );
  }

  void _addInstallmentDialog(Map<String, dynamic> loan) {
    final amtCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${widget.strings.addInstallment} (${loan['person_name']})'),
        content: TextField(
          controller: amtCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: widget.strings.amount),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(widget.strings.cancel)),
          ElevatedButton(
            onPressed: () async {
              final addAmt = double.tryParse(amtCtrl.text.trim()) ?? 0;
              if (addAmt <= 0) return;
              final db = await DatabaseHelper.instance.database;
              final newPaid = (loan['paid_amount'] as num).toDouble() + addAmt;
              await db.update('loans', {'paid_amount': newPaid}, where: 'id = ?', whereArgs: [loan['id']]);
              await db.insert('loan_installments', {
                'loan_id': loan['id'],
                'amount': addAmt,
                'date_time': DateTime.now().toIso8601String(),
              });
              if (ctx.mounted) Navigator.pop(ctx);
              _loadLoans();
            },
            child: Text(widget.strings.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');
    return Scaffold(
      appBar: AppBar(title: Text(widget.strings.loans)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addLoanDialog,
        icon: const Icon(Icons.add),
        label: Text(widget.strings.isUrdu ? 'نیا قرض' : 'New Loan'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _loans.length,
        itemBuilder: (ctx, i) {
          final l = _loans[i];
          final total = (l['total_amount'] as num).toDouble();
          final paid = (l['paid_amount'] as num).toDouble();
          final rem = (total - paid).clamp(0, total);
          final isGiven = l['type'] == 'given';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Gradient3DCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l['person_name'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isGiven ? Colors.teal.withOpacity(0.15) : Colors.orange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isGiven ? widget.strings.loanGiven : widget.strings.loanTaken,
                          style: TextStyle(color: isGiven ? Colors.teal : Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${widget.strings.isUrdu ? "کل رقم" : "Total"}: ${fmt.format(total)}  |  ${widget.strings.isUrdu ? "وصول/ادا" : "Paid"}: ${fmt.format(paid)}'),
                  Text(
                    '${widget.strings.remaining}: ${fmt.format(rem)}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: rem > 0 ? Colors.redAccent : Colors.green),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (rem > 0)
                        Expanded(
                          child: Gradient3DButton(
                            label: widget.strings.addInstallment,
                            height: 40,
                            colors: const [Color(0xFF0284C7), Color(0xFF1D4ED8)],
                            onTap: () => _addInstallmentDialog(l),
                          ),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.grey),
                        onPressed: () async {
                          final db = await DatabaseHelper.instance.database;
                          await db.delete('loans', where: 'id = ?', whereArgs: [l['id']]);
                          _loadLoans();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class RemindersScreen extends StatefulWidget {
  final AppStrings strings;
  const RemindersScreen({super.key, required this.strings});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<Map<String, dynamic>> _reminders = [];

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('reminders', orderBy: 'is_completed ASC, date_time ASC');
    setState(() => _reminders = rows);
  }

  void _addReminderDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String priority = 'normal';
    String repeat = 'once';
    DateTime dt = DateTime.now().add(const Duration(hours: 1));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(widget.strings.reminders),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: InputDecoration(labelText: widget.strings.reminderTitle)),
                TextField(controller: descCtrl, decoration: InputDecoration(labelText: widget.strings.reminderDesc)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: priority,
                  decoration: InputDecoration(labelText: widget.strings.priority),
                  items: [
                    DropdownMenuItem(value: 'normal', child: Text(widget.strings.normal)),
                    DropdownMenuItem(value: 'urgent', child: Text(widget.strings.urgent)),
                  ],
                  onChanged: (v) => setS(() => priority = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: repeat,
                  decoration: InputDecoration(labelText: widget.strings.repeat),
                  items: [
                    DropdownMenuItem(value: 'once', child: Text(widget.strings.once)),
                    DropdownMenuItem(value: 'daily', child: Text(widget.strings.daily)),
                    DropdownMenuItem(value: 'weekly', child: Text(widget.strings.weekly)),
                    DropdownMenuItem(value: 'monthly', child: Text(widget.strings.monthly)),
                    DropdownMenuItem(value: 'yearly', child: Text(widget.strings.yearly)),
                  ],
                  onChanged: (v) => setS(() => repeat = v!),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: dt,
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2035),
                          );
                          if (d != null) setS(() => dt = DateTime(d.year, d.month, d.day, dt.hour, dt.minute));
                        },
                        child: Text(DateFormat('dd MMM yyyy').format(dt)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(dt));
                          if (t != null) setS(() => dt = DateTime(dt.year, dt.month, dt.day, t.hour, t.minute));
                        },
                        child: Text(DateFormat('hh:mm a').format(dt)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(widget.strings.cancel)),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final db = await DatabaseHelper.instance.database;
                final id = await db.insert('reminders', {
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'date_time': dt.toIso8601String(),
                  'priority': priority,
                  'repeat_type': repeat,
                  'is_completed': 0,
                });
                await NotificationService.instance.scheduleReminder(
                  id: id,
                  title: titleCtrl.text.trim(),
                  body: descCtrl.text.trim(),
                  scheduledTime: dt,
                  repeat: repeat,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                _loadReminders();
              },
              child: Text(widget.strings.save),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.strings.reminders)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addReminderDialog,
        icon: const Icon(Icons.add_alarm),
        label: Text(widget.strings.isUrdu ? 'نیا ریمائنڈر' : 'New Reminder'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _reminders.length,
        itemBuilder: (ctx, i) {
          final r = _reminders[i];
          final done = r['is_completed'] == 1;
          final urgent = r['priority'] == 'urgent';
          final dt = DateTime.parse(r['date_time'] as String);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Gradient3DCard(
              child: CheckboxListTile(
                value: done,
                onChanged: (v) async {
                  final db = await DatabaseHelper.instance.database;
                  await db.update('reminders', {'is_completed': (v ?? false) ? 1 : 0}, where: 'id = ?', whereArgs: [r['id']]);
                  if (v == true) await NotificationService.instance.cancelReminder(r['id'] as int);
                  _loadReminders();
                },
                title: Text(
                  r['title'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: urgent && !done ? Colors.redAccent : null,
                  ),
                ),
                subtitle: Text(
                  '${DateFormat('dd MMM yyyy • hh:mm a').format(dt)} (${r['repeat_type']})\n${r['description'] ?? ''}',
                ),
                secondary: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final db = await DatabaseHelper.instance.database;
                    await NotificationService.instance.cancelReminder(r['id'] as int);
                    await db.delete('reminders', where: 'id = ?', whereArgs: [r['id']]);
                    _loadReminders();
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final AppStrings strings;
  final bool isDark;
  final bool isUrdu;
  final ValueChanged<bool> onToggleTheme;
  final ValueChanged<bool> onToggleLang;
  final VoidCallback onDataRestored;

  const SettingsScreen({
    super.key,
    required this.strings,
    required this.isDark,
    required this.isUrdu,
    required this.onToggleTheme,
    required this.onToggleLang,
    required this.onDataRestored,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Gradient3DCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(strings.language),
                  subtitle: Text(isUrdu ? 'اردو فعال ہے' : 'English Active'),
                  value: isUrdu,
                  onChanged: onToggleLang,
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(strings.darkMode),
                  value: isDark,
                  onChanged: onToggleTheme,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Gradient3DButton(
            label: strings.manageCategories,
            icon: Icons.category_rounded,
            colors: const [Color(0xFF0D9488), Color(0xFF0369A1)],
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryManagerScreen(strings: strings))),
          ),
          const SizedBox(height: 12),
          Gradient3DButton(
            label: strings.createBackup,
            icon: Icons.cloud_upload_rounded,
            colors: const [Color(0xFF6366F1), Color(0xFF4338CA)],
            onTap: () async {
              final jsonStr = await DatabaseHelper.instance.exportJsonBackup();
              final dir = await getTemporaryDirectory();
              final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
              final file = File('${dir.path}/GhareluHisab_Backup_$stamp.json');
              await file.writeAsString(jsonStr);
              await Share.shareXFiles([XFile(file.path)], text: 'Gharelu Hisab Backup File');
            },
          ),
          const SizedBox(height: 12),
          Gradient3DButton(
            label: strings.restoreBackup,
            icon: Icons.restore_rounded,
            colors: const [Color(0xFFD97706), Color(0xFFB45309)],
            onTap: () async {
              final result = await FilePicker.platform.pickFiles(type: FileType.any);
              if (result != null && result.files.single.path != null) {
                final file = File(result.files.single.path!);
                final content = await file.readAsString();
                await DatabaseHelper.instance.restoreJsonBackup(content);
                onDataRestored();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.isUrdu ? 'ڈیٹا کامیابی سے بحال ہوگیا!' : 'Backup restored successfully!')),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 12),
          Gradient3DButton(
            label: strings.securityPin,
            icon: Icons.lock_reset_rounded,
            colors: const [Color(0xFF475569), Color(0xFF1E293B)],
            onTap: () {
              final ctrl = TextEditingController();
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(strings.securityPin),
                  content: TextField(
                    controller: ctrl,
                    maxLength: 4,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: '4-digit PIN'),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text(strings.cancel)),
                    ElevatedButton(
                      onPressed: () async {
                        if (ctrl.text.length == 4) {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString('app_pin', ctrl.text);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      child: Text(strings.save),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CategoryManagerScreen extends StatefulWidget {
  final AppStrings strings;
  const CategoryManagerScreen({super.key, required this.strings});

  @override
  State<CategoryManagerScreen> createState() => _CategoryManagerScreenState();
}

class _CategoryManagerScreenState extends State<CategoryManagerScreen> {
  String _type = 'expense';
  List<Map<String, dynamic>> _mains = [];
  Map<int, List<Map<String, dynamic>>> _subsMap = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = await DatabaseHelper.instance.database;
    final mains = await db.query('main_categories', where: 'type = ?', whereArgs: [_type]);
    final Map<int, List<Map<String, dynamic>>> map = {};
    for (var m in mains) {
      final id = m['id'] as int;
      map[id] = await db.query('sub_categories', where: 'main_id = ?', whereArgs: [id]);
    }
    setState(() {
      _mains = mains;
      _subsMap = map;
    });
  }

  void _promptName({String? initial, required ValueChanged<String> onSave}) {
    final ctrl = TextEditingController(text: initial ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.strings.manageCategories),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(widget.strings.cancel)),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                onSave(ctrl.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: Text(widget.strings.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.strings.manageCategories)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _promptName(onSave: (name) async {
          final db = await DatabaseHelper.instance.database;
          await db.insert('main_categories', {'name': name, 'type': _type});
          _load();
        }),
        icon: const Icon(Icons.add),
        label: Text(widget.strings.isUrdu ? 'نئی مین کیٹیگری' : 'New Main Category'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'expense', label: Text(widget.strings.expense)),
                ButtonSegment(value: 'income', label: Text(widget.strings.income)),
              ],
              selected: {_type},
              onSelectionChanged: (s) {
                setState(() => _type = s.first);
                _load();
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _mains.length,
              itemBuilder: (ctx, i) {
                final m = _mains[i];
                final mid = m['id'] as int;
                final subs = _subsMap[mid] ?? [];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Gradient3DCard(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      title: Text(m['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _promptName(
                              initial: m['name'] as String,
                              onSave: (newName) async {
                                final db = await DatabaseHelper.instance.database;
                                await db.update('main_categories', {'name': newName}, where: 'id = ?', whereArgs: [mid]);
                                _load();
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Colors.teal),
                            onPressed: () => _promptName(onSave: (subName) async {
                              final db = await DatabaseHelper.instance.database;
                              await db.insert('sub_categories', {'main_id': mid, 'name': subName});
                              _load();
                            }),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                            onPressed: () async {
                              final db = await DatabaseHelper.instance.database;
                              await db.delete('sub_categories', where: 'main_id = ?', whereArgs: [mid]);
                              await db.delete('main_categories', where: 'id = ?', whereArgs: [mid]);
                              _load();
                            },
                          ),
                        ],
                      ),
                      children: subs.map((s) {
                        final sid = s['id'] as int;
                        return ListTile(
                          title: Text(s['name'] as String),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => _promptName(
                                  initial: s['name'] as String,
                                  onSave: (newName) async {
                                    final db = await DatabaseHelper.instance.database;
                                    await db.update('sub_categories', {'name': newName}, where: 'id = ?', whereArgs: [sid]);
                                    _load();
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18, color: Colors.redAccent),
                                onPressed: () async {
                                  final db = await DatabaseHelper.instance.database;
                                  await db.delete('sub_categories', where: 'id = ?', whereArgs: [sid]);
                                  _load();
                                },
                              ),
                            ],
                          ),
                        );
                      }).toList(),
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
