import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const FbXToolsApp());
}

class FbXToolsApp extends StatelessWidget {
  const FbXToolsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FB X Tools',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1320),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.dark,
        ),
      ),
      home: const WorkspaceScreen(),
    );
  }
}

enum AutomationMode { createAccount, forgetOtp }
enum FbSurface { lite, web }
enum QueueStatus { pending, running, done, failed }

class CountryPreset {
  final String dialCode;
  final String iso;
  final String name;
  final String locale;
  final List<String> firstNames;
  final List<String> lastNames;

  const CountryPreset({
    required this.dialCode,
    required this.iso,
    required this.name,
    required this.locale,
    required this.firstNames,
    required this.lastNames,
  });
}

class QueueNumber {
  final String id;
  final String phone;
  final String iso;
  final String countryName;
  final String locale;
  QueueStatus status;
  String note;

  QueueNumber({
    required this.id,
    required this.phone,
    required this.iso,
    required this.countryName,
    required this.locale,
    this.status = QueueStatus.pending,
    this.note = '',
  });
}

class AccountRecord {
  final String phone;
  final String fullName;
  final String dob;
  final String password;
  final String iso;
  final String mode;
  final String status;

  const AccountRecord({
    required this.phone,
    required this.fullName,
    required this.dob,
    required this.password,
    required this.iso,
    required this.mode,
    required this.status,
  });
}

class SlotState {
  final int index;
  QueueNumber? currentNumber;
  String firstName = '';
  String lastName = '';
  int day = 12;
  int month = 5;
  int year = 1998;
  String password = '';
  String locale = 'en_US';
  String statusText = 'idle';
  int resendCount = 0;
  int tickCount = 0;
  late WebViewController controller;

  SlotState(this.index);

  String get fullName => '$firstName $lastName'.trim();
  String get dob =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
}

class CountryDb {
  static final Random _rng = Random();

  static const List<CountryPreset> presets = [
    CountryPreset(
      dialCode: '+39',
      iso: 'IT',
      name: 'Italy',
      locale: 'it_IT',
      firstNames: [
        'Luca', 'Marco', 'Matteo', 'Alessandro', 'Sofia',
        'Giulia', 'Lorenzo', 'Andrea', 'Chiara', 'Davide',
        'Elena', 'Francesco', 'Sara', 'Simone', 'Martina',
      ],
      lastNames: [
        'Rossi', 'Russo', 'Ferrari', 'Esposito', 'Bianchi',
        'Romano', 'Colombo', 'Ricci', 'Marino', 'Greco',
      ],
    ),
    CountryPreset(
      dialCode: '+880',
      iso: 'BD',
      name: 'Bangladesh',
      locale: 'bn_IN',
      firstNames: [
        'Tanvir', 'Mehedi', 'Rakib', 'Sabbir', 'Nusrat',
        'Farhana', 'Ariful', 'Shakib', 'Mim', 'Jannat',
        'Hasan', 'Imran', 'Tania', 'Sadia', 'Nayeem',
      ],
      lastNames: [
        'Ahmed', 'Hasan', 'Islam', 'Hossain', 'Rahman',
        'Khan', 'Akter', 'Chowdhury', 'Sarkar', 'Mia',
      ],
    ),
    CountryPreset(
      dialCode: '+1',
      iso: 'US',
      name: 'United States',
      locale: 'en_US',
      firstNames: [
        'James', 'Liam', 'Noah', 'Olivia', 'Emma',
        'Sophia', 'Mason', 'Lucas', 'Ava', 'Ethan',
        'Chloe', 'Daniel', 'Grace', 'Logan', 'Hannah',
      ],
      lastNames: [
        'Smith', 'Johnson', 'Williams', 'Brown', 'Jones',
        'Miller', 'Davis', 'Wilson', 'Taylor', 'Clark',
      ],
    ),
    CountryPreset(
      dialCode: '+44',
      iso: 'GB',
      name: 'United Kingdom',
      locale: 'en_GB',
      firstNames: [
        'Oliver', 'George', 'Harry', 'Amelia', 'Isla',
        'Jack', 'Emily', 'Charlie', 'Poppy', 'Arthur',
        'Freya', 'Leo', 'Sophie', 'Oscar', 'Lily',
      ],
      lastNames: [
        'Taylor', 'Davies', 'Evans', 'Thomas', 'Roberts',
        'Walker', 'Wright', 'Thompson', 'White', 'Hughes',
      ],
    ),
    CountryPreset(
      dialCode: '+49',
      iso: 'DE',
      name: 'Germany',
      locale: 'de_DE',
      firstNames: [
        'Lukas', 'Leon', 'Finn', 'Mia', 'Hannah',
        'Jonas', 'Lena', 'Paul', 'Anna', 'Felix',
        'Laura', 'Tim', 'Julia', 'Max', 'Lea',
      ],
      lastNames: [
        'Mueller', 'Schmidt', 'Schneider', 'Fischer', 'Weber',
        'Meyer', 'Wagner', 'Becker', 'Hoffmann', 'Schulz',
      ],
    ),
    CountryPreset(
      dialCode: '+62',
      iso: 'ID',
      name: 'Indonesia',
      locale: 'id_ID',
      firstNames: [
        'Budi', 'Andi', 'Rizky', 'Siti', 'Putri',
        'Agus', 'Dewi', 'Fajar', 'Nadia', 'Hendra',
        'Ayu', 'Dimas', 'Rina', 'Yoga', 'Lestari',
      ],
      lastNames: [
        'Santoso', 'Wijaya', 'Saputra', 'Pratama', 'Hidayat',
        'Kusuma', 'Nugroho', 'Setiawan', 'Permana', 'Utami',
      ],
    ),
    CountryPreset(
      dialCode: '+91',
      iso: 'IN',
      name: 'India',
      locale: 'en_IN',
      firstNames: [
        'Aarav', 'Rohan', 'Vikram', 'Priya', 'Ananya',
        'Rahul', 'Neha', 'Aditya', 'Pooja', 'Karan',
      ],
      lastNames: [
        'Sharma', 'Verma', 'Patel', 'Singh', 'Kumar',
        'Gupta', 'Das', 'Nair', 'Reddy', 'Joshi',
      ],
    ),
    CountryPreset(
      dialCode: '+33',
      iso: 'FR',
      name: 'France',
      locale: 'fr_FR',
      firstNames: [
        'Lucas', 'Hugo', 'Gabriel', 'Emma', 'Jade',
        'Louis', 'Louise', 'Leo', 'Alice', 'Jules',
      ],
      lastNames: [
        'Martin', 'Bernard', 'Dubois', 'Thomas', 'Robert',
        'Richard', 'Petit', 'Durand', 'Leroy', 'Moreau',
      ],
    ),
    CountryPreset(
      dialCode: '+84',
      iso: 'VN',
      name: 'Vietnam',
      locale: 'vi_VN',
      firstNames: [
        'Minh', 'Anh', 'Huy', 'Linh', 'Trang',
        'Nam', 'Thao', 'Duc', 'Ngoc', 'Khoa',
      ],
      lastNames: [
        'Nguyen', 'Tran', 'Le', 'Pham', 'Hoang',
        'Phan', 'Vu', 'Dang', 'Bui', 'Do',
      ],
    ),
    CountryPreset(
      dialCode: '+63',
      iso: 'PH',
      name: 'Philippines',
      locale: 'tl_PH',
      firstNames: [
        'Mark', 'John', 'Joshua', 'Angel', 'Nicole',
        'Christian', 'Bea', 'Carlo', 'Mae', 'Kevin',
      ],
      lastNames: [
        'Santos', 'Reyes', 'Cruz', 'Bautista', 'Ocampo',
        'Garcia', 'Mendoza', 'Torres', 'Flores', 'Ramos',
      ],
    ),
    CountryPreset(
      dialCode: '+55',
      iso: 'BR',
      name: 'Brazil',
      locale: 'pt_BR',
      firstNames: [
        'Gabriel', 'Lucas', 'Matheus', 'Julia', 'Beatriz',
        'Pedro', 'Mariana', 'Rafael', 'Larissa', 'Felipe',
      ],
      lastNames: [
        'Silva', 'Santos', 'Oliveira', 'Souza', 'Rodrigues',
        'Ferreira', 'Alves', 'Pereira', 'Lima', 'Costa',
      ],
    ),
  ];

  static CountryPreset detect(String rawPhone) {
    final cleaned = rawPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final normalized = cleaned.startsWith('+')
        ? cleaned
        : (cleaned.isNotEmpty ? '+$cleaned' : '');

    final sorted = List<CountryPreset>.from(presets)
      ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));

    for (final p in sorted) {
      if (normalized.startsWith(p.dialCode)) return p;
    }
    return presets[2]; // Default US
  }

  static String randomPassword({int length = 10}) {
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower = 'abcdefghijkmnopqrstuvwxyz';
    const digits = '23456789';
    const symbols = '@#\$!&';
    const all = '$upper$lower$digits$symbols';

    final list = <String>[
      upper[_rng.nextInt(upper.length)],
      lower[_rng.nextInt(lower.length)],
      digits[_rng.nextInt(digits.length)],
      symbols[_rng.nextInt(symbols.length)],
    ];
    while (list.length < length) {
      list.add(all[_rng.nextInt(all.length)]);
    }
    list.shuffle(_rng);
    return list.join();
  }

  static void fillRandomIdentity(
    SlotState slot, {
    required CountryPreset country,
    required String languageMode,
    required bool autoPassword,
    required String manualPassword,
  }) {
    slot.firstName = country.firstNames[_rng.nextInt(country.firstNames.length)];
    slot.lastName = country.lastNames[_rng.nextInt(country.lastNames.length)];
    slot.year = 1990 + _rng.nextInt(15);
    slot.month = 1 + _rng.nextInt(12);
    slot.day = 1 + _rng.nextInt(28);
    slot.password = (autoPassword || manualPassword.trim().isEmpty)
        ? randomPassword()
        : manualPassword.trim();

    if (languageMode == 'Auto ISO') {
      slot.locale = country.locale;
    } else if (languageMode == 'English') {
      slot.locale = 'en_US';
    } else if (languageMode == 'বাংলা') {
      slot.locale = 'bn_IN';
    } else if (languageMode == 'Indo') {
      slot.locale = 'id_ID';
    } else if (languageMode == 'العربية') {
      slot.locale = 'ar_AR';
    } else {
      slot.locale = country.locale;
    }
  }
}

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  // Core settings matching screenshots
  AutomationMode _mode = AutomationMode.createAccount;
  FbSurface _surface = FbSurface.lite;
  int _slotCount = 10;
  bool _autoContinueQueue = true;
  int _otpResendLimit = 3;
  bool _autoPassword = false;
  String _languageMode = 'Auto ISO';
  bool _isRunning = false;

  final TextEditingController _manualPassCtrl =
      TextEditingController(text: 'Salam@18');
  final TextEditingController _bulkNumbersCtrl = TextEditingController();

  final List<QueueNumber> _queue = [];
  final List<AccountRecord> _accounts = [];
  final List<SlotState> _slots = [];
  Timer? _automationTimer;

  // Settings modal state
  int _sidebarTab = 0; // 0: Settings, 1: Numbers, 2: Slots, 3: Accounts
  int _settingsSubTab = 0; // 0: Mode, 1: Windows
  String _queueFilter = 'All';

  @override
  void initState() {
    super.initState();
    _rebuildSlots();
  }

  @override
  void dispose() {
    _automationTimer?.cancel();
    _manualPassCtrl.dispose();
    _bulkNumbersCtrl.dispose();
    super.dispose();
  }

  String _targetUrl(String locale) {
    final host = _surface == FbSurface.lite
        ? 'https://m.facebook.com'
        : 'https://www.facebook.com';
    final path = _mode == AutomationMode.createAccount
        ? '/reg/'
        : '/login/identify/';
    return '$host$path?locale=$locale';
  }

  void _rebuildSlots() {
    _slots.clear();
    for (int i = 0; i < _slotCount; i++) {
      final slot = SlotState(i + 1);
      final ua = _surface == FbSurface.lite
          ? 'Mozilla/5.0 (Linux; Android 13; SM-S908B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Mobile Safari/537.36'
          : 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36';

      slot.controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setUserAgent(ua)
        ..loadRequest(Uri.parse(_targetUrl('en_US')));

      _slots.add(slot);
    }
  }

  void _addNumbersToQueue() {
    final lines = _bulkNumbersCtrl.text
        .split(RegExp(r'[\n,;]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (lines.isEmpty) return;

    setState(() {
      for (final raw in lines) {
        final normalized = raw.startsWith('+') ? raw : '+$raw';
        final country = CountryDb.detect(normalized);
        _queue.add(QueueNumber(
          id: '${DateTime.now().microsecondsSinceEpoch}_${_queue.length}',
          phone: normalized,
          iso: country.iso,
          countryName: country.name,
          locale: country.locale,
        ));
      }
      _bulkNumbersCtrl.clear();
    });
  }

  QueueNumber? _takeNextPending() {
    for (final q in _queue) {
      if (q.status == QueueStatus.pending) {
        q.status = QueueStatus.running;
        return q;
      }
    }
    return null;
  }

  Future<void> _assignAndStartSlot(SlotState slot, {bool clearSession = false}) async {
    if (clearSession) {
      await slot.controller.clearCache();
      await slot.controller.clearLocalStorage();
    }

    final nextNum = _takeNextPending();
    if (nextNum == null) {
      slot.currentNumber = null;
      slot.statusText = 'queue empty';
      if (mounted) setState(() {});
      return;
    }

    final country = CountryDb.detect(nextNum.phone);
    CountryDb.fillRandomIdentity(
      slot,
      country: country,
      languageMode: _languageMode,
      autoPassword: _autoPassword,
      manualPassword: _manualPassCtrl.text,
    );

    slot.currentNumber = nextNum;
    slot.resendCount = 0;
    slot.tickCount = 0;
    slot.statusText = 'loading ${nextNum.iso}';
    await slot.controller.loadRequest(Uri.parse(_targetUrl(slot.locale)));
    if (mounted) setState(() {});
  }

  Future<void> _startAutomation() async {
    if (_queue.where((q) => q.status == QueueStatus.pending).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('আগে Numbers ট্যাবে গিয়ে নাম্বার অ্যাড করুন!')),
      );
      return;
    }

    setState(() => _isRunning = true);

    for (final slot in _slots) {
      if (slot.currentNumber == null ||
          slot.currentNumber!.status != QueueStatus.running) {
        await _assignAndStartSlot(slot);
      }
    }

    _automationTimer?.cancel();
    _automationTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_isRunning) return;
      for (final slot in _slots) {
        _tickSlot(slot);
      }
    });
  }

  void _stopAutomation() {
    _automationTimer?.cancel();
    setState(() {
      _isRunning = false;
      for (final slot in _slots) {
        if (slot.statusText != 'idle') {
          slot.statusText = 'paused';
        }
      }
    });
  }

  Future<void> _clearAllSessions() async {
    _stopAutomation();
    await WebViewCookieManager().clearCookies();
    for (final slot in _slots) {
      await slot.controller.clearCache();
      await slot.controller.clearLocalStorage();
      slot.currentNumber = null;
      slot.resendCount = 0;
      slot.statusText = 'idle';
      await slot.controller.loadRequest(Uri.parse(_targetUrl('en_US')));
    }
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('সব ব্রাউজার রিসেট ও ক্লিয়ার করা হয়েছে')),
      );
    }
  }

  String _buildStepJs(SlotState s) {
    final fName = jsonEncode(s.firstName);
    final lName = jsonEncode(s.lastName);
    final phone = jsonEncode(s.currentNumber?.phone ?? '');
    final pass = jsonEncode(s.password);
    final isCreate = _mode == AutomationMode.createAccount;

    return '''
      (function() {
        try {
          var bodyText = (document.body.innerText || '').toLowerCase();
          if (bodyText.indexOf('account has been disabled') !== -1 ||
              bodyText.indexOf('suspended') !== -1 ||
              bodyText.indexOf('invalid phone') !== -1 ||
              bodyText.indexOf('enter a valid') !== -1 ||
              bodyText.indexOf('no search results') !== -1 ||
              bodyText.indexOf('try again later') !== -1) {
            return 'ERROR_DETECTED';
          }

          function setVal(el, val) {
            if (!el || !val || el.value === val) return false;
            var proto = el.tagName === 'SELECT'
              ? window.HTMLSelectElement.prototype
              : window.HTMLInputElement.prototype;
            var setter = Object.getOwnPropertyDescriptor(proto, 'value').set;
            if (setter) setter.call(el, val); else el.value = val;
            el.dispatchEvent(new Event('input', { bubbles: true }));
            el.dispatchEvent(new Event('change', { bubbles: true }));
            return true;
          }

          function findVisible(sels) {
            for (var i = 0; i < sels.length; i++) {
              var el = document.querySelector(sels[i]);
              if (el && el.offsetParent !== null) return el;
            }
            return null;
          }

          var changed = false;

          if ($isCreate) {
            var fn = findVisible(['input[name="firstname"]', 'input[name="first_name"]', 'input[aria-label*="First" i]']);
            var ln = findVisible(['input[name="lastname"]', 'input[name="last_name"]', 'input[aria-label*="Surname" i]', 'input[aria-label*="Last" i]']);
            if (fn && setVal(fn, $fName)) changed = true;
            if (ln && setVal(ln, $lName)) changed = true;

            var d = document.querySelector('select[name="birthday_day"], #day');
            var m = document.querySelector('select[name="birthday_month"], #month');
            var y = document.querySelector('select[name="birthday_year"], #year');
            if (d && setVal(d, '${s.day}')) changed = true;
            if (m && setVal(m, '${s.month}')) changed = true;
            if (y && setVal(y, '${s.year}')) changed = true;

            var dateEl = findVisible(['input[type="date"]']);
            if (dateEl) {
              var isoDate = '${s.year}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}';
              if (setVal(dateEl, isoDate)) changed = true;
            }

            var gender = document.querySelector('input[name="sex"][value="2"], input[name="sex"][value="1"]');
            if (gender && !gender.checked) { gender.click(); changed = true; }
          }

          var ph = findVisible([
            'input[name="reg_email__"]',
            'input[name="email"]',
            'input[type="tel"]',
            'input[name="contactpoint"]',
            'input[aria-label*="Mobile" i]',
            'input[placeholder*="Mobile" i]'
          ]);
          if (ph && setVal(ph, $phone)) changed = true;

          var pw = findVisible(['input[name="reg_passwd__"]', 'input[type="password"]']);
          if (pw && setVal(pw, $pass)) changed = true;

          if (changed) return 'FILLED';

          // Check OTP / Resend button
          var btns = Array.from(document.querySelectorAll('button, a, input[type="submit"], div[role="button"]'));
          for (var i = 0; i < btns.length; i++) {
            var b = btns[i];
            if (!b || b.offsetParent === null) continue;
            var txt = (b.innerText || b.value || '').trim().toLowerCase();
            if (txt.indexOf('resend') !== -1 || txt.indexOf('send code again') !== -1 || txt.indexOf('আবার কোড') !== -1) {
              b.click();
              return 'RESEND_CLICKED';
            }
          }

          // Click Next / Continue / Sign Up / Search
          var actions = ['get started', 'create new account', 'next', 'continue', 'sign up', 'search', 'send code', 'পরবর্তী', 'চালিয়ে যান'];
          for (var j = 0; j < btns.length; j++) {
            var btn = btns[j];
            if (!btn || btn.offsetParent === null) continue;
            var label = (btn.innerText || btn.value || '').trim().toLowerCase();
            for (var k = 0; k < actions.length; k++) {
              if (label === actions[k] || label.indexOf(actions[k]) !== -1) {
                btn.click();
                return 'CLICKED_NEXT';
              }
            }
          }

          return 'WAITING';
        } catch (e) {
          return 'JS_ERR';
        }
      })();
    ''';
  }

  Future<void> _tickSlot(SlotState slot) async {
    final q = slot.currentNumber;
    if (q == null || q.status != QueueStatus.running) return;

    slot.tickCount++;
    try {
      final raw = await slot.controller.runJavaScriptReturningResult(_buildStepJs(slot));
      final res = raw.toString().replaceAll('"', '').trim();

      if (res == 'FILLED') {
        slot.statusText = 'filled ${q.iso}';
      } else if (res == 'CLICKED_NEXT') {
        slot.statusText = 'next step...';
      } else if (res == 'RESEND_CLICKED') {
        slot.resendCount++;
        slot.statusText = 'OTP resend ${slot.resendCount}/$_otpResendLimit';
        if (slot.resendCount >= _otpResendLimit) {
          await _finishSlot(slot, success: true, reason: 'OTP limit reached');
          return;
        }
      } else if (res == 'ERROR_DETECTED' || slot.tickCount > 25) {
        await _finishSlot(
          slot,
          success: false,
          reason: res == 'ERROR_DETECTED' ? 'Number/Step Error' : 'Timeout',
        );
        return;
      }

      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _finishSlot(
    SlotState slot, {
    required bool success,
    required String reason,
  }) async {
    final q = slot.currentNumber;
    if (q != null) {
      q.status = success ? QueueStatus.done : QueueStatus.failed;
      q.note = reason;
      if (success) {
        _accounts.insert(
          0,
          AccountRecord(
            phone: q.phone,
            fullName: slot.fullName,
            dob: slot.dob,
            password: slot.password,
            iso: q.iso,
            mode: _mode == AutomationMode.createAccount ? 'CREATE' : 'FORGET',
            status: reason,
          ),
        );
      }
    }

    slot.statusText = success ? 'done' : 'failed';
    if (mounted) setState(() {});

    if (_autoContinueQueue && _isRunning) {
      await _assignAndStartSlot(slot, clearSession: true);
    }
  }

  void _openControlSettings() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void syncState(VoidCallback fn) {
              setState(fn);
              setModalState(() {});
            }

            final pendingCount =
                _queue.where((e) => e.status == QueueStatus.pending).length;
            final runningCount =
                _queue.where((e) => e.status == QueueStatus.running).length;
            final doneCount =
                _queue.where((e) => e.status == QueueStatus.done).length;
            final failedCount =
                _queue.where((e) => e.status == QueueStatus.failed).length;

            return Dialog(
              backgroundColor: const Color(0xFF111827),
              insetPadding: const EdgeInsets.all(12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFF2B3548)),
              ),
              child: SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(context).size.height * 0.88,
                child: Row(
                  children: [
                    // Left Sidebar
                    Container(
                      width: 135,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0B101B),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(14),
                        ),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Control Settings',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF60A5FA),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              _miniTag(
                                _mode == AutomationMode.createAccount
                                    ? 'CREATE'
                                    : 'FORGET',
                                Colors.green,
                              ),
                              const SizedBox(width: 4),
                              _miniTag(
                                _surface == FbSurface.lite ? 'LITE' : 'WEB',
                                Colors.redAccent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _sidebarItem(
                            icon: Icons.settings,
                            label: 'Settings',
                            active: _sidebarTab == 0,
                            onTap: () => syncState(() => _sidebarTab = 0),
                          ),
                          _sidebarItem(
                            icon: Icons.format_list_numbered,
                            label: 'Numbers',
                            badge: '${_queue.length}',
                            active: _sidebarTab == 1,
                            onTap: () => syncState(() => _sidebarTab = 1),
                          ),
                          _sidebarItem(
                            icon: Icons.grid_view,
                            label: '$_slotCount Slots',
                            badge: '$runningCount',
                            active: _sidebarTab == 2,
                            onTap: () => syncState(() => _sidebarTab = 2),
                          ),
                          _sidebarItem(
                            icon: Icons.person_outline,
                            label: 'Accounts',
                            badge: '${_accounts.length}',
                            active: _sidebarTab == 3,
                            onTap: () => syncState(() => _sidebarTab = 3),
                          ),
                          const Spacer(),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              if (_isRunning) {
                                _stopAutomation();
                              } else {
                                _startAutomation();
                              }
                            },
                            icon: Icon(
                              _isRunning ? Icons.stop : Icons.play_arrow,
                              size: 16,
                            ),
                            label: Text(
                              _isRunning ? 'STOP' : 'START ${_slotCount}X',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isRunning
                                  ? Colors.redAccent
                                  : const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Right Content Area
                    Expanded(
                      child: Column(
                        children: [
                          // Top status bar
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Color(0xFF1F2937)),
                              ),
                            ),
                            child: Row(
                              children: [
                                _miniTag(
                                  _isRunning ? 'RUNNING' : 'STANDBY',
                                  _isRunning ? Colors.green : Colors.amber,
                                ),
                                const SizedBox(width: 6),
                                _miniTag(
                                  'Lang: $_languageMode',
                                  Colors.blueAccent,
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _clearAllSessions();
                                  },
                                  child: const Text(
                                    'Clear All',
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                              ],
                            ),
                          ),

                          Expanded(
                            child: _sidebarTab == 0
                                ? _buildSettingsContent(syncState)
                                : _sidebarTab == 1
                                    ? _buildNumbersContent(
                                        syncState,
                                        pendingCount,
                                        runningCount,
                                        doneCount,
                                        failedCount,
                                      )
                                    : _sidebarTab == 2
                                        ? _buildSlotsContent(syncState)
                                        : _buildAccountsContent(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSettingsContent(void Function(VoidCallback) syncState) {
    return Container(
      color: const Color(0xFFF3F6FB),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Mode'),
                  selected: _settingsSubTab == 0,
                  onSelected: (_) => syncState(() => _settingsSubTab = 0),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Windows & Pass'),
                  selected: _settingsSubTab == 1,
                  onSelected: (_) => syncState(() => _settingsSubTab = 1),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: _settingsSubTab == 0
                  ? [
                      const Text(
                        '1. Automation Mode',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _modeCard(
                              title: 'Create Account',
                              sub: 'Auto name, DOB, number & password',
                              selected: _mode == AutomationMode.createAccount,
                              onTap: () => syncState(() {
                                _mode = AutomationMode.createAccount;
                              }),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _modeCard(
                              title: 'Forget OTP',
                              sub: 'Find account, send code & reset',
                              selected: _mode == AutomationMode.forgetOtp,
                              onTap: () => syncState(() {
                                _mode = AutomationMode.forgetOtp;
                              }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Card(
                        color: Colors.white,
                        child: SwitchListTile(
                          title: const Text(
                            'Auto-Continue Queue 24/7',
                            style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: const Text(
                            'একটা নাম্বার শেষ বা ফেইল হলে অটো পরের নাম্বার নিয়ে নতুন করে শুরু করবে',
                            style: TextStyle(color: Colors.black54, fontSize: 12),
                          ),
                          value: _autoContinueQueue,
                          onChanged: (v) =>
                              syncState(() => _autoContinueQueue = v),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '2. OTP Resend Count (Forget & Create)',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [1, 2, 3, 4, 5, 6, 7].map((n) {
                          final active = _otpResendLimit == n;
                          return ChoiceChip(
                            label: Text('${n}x'),
                            selected: active,
                            selectedColor: Colors.deepOrange,
                            onSelected: (_) =>
                                syncState(() => _otpResendLimit = n),
                          );
                        }).toList(),
                      ),
                    ]
                  : [
                      const Text(
                        '1. Facebook Surface & Parallel Windows',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _modeCard(
                              title: 'FB Lite (m.fb)',
                              sub: 'm.facebook.com — Fast & lightweight',
                              selected: _surface == FbSurface.lite,
                              onTap: () => syncState(() {
                                _surface = FbSurface.lite;
                                _rebuildSlots();
                              }),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _modeCard(
                              title: 'Official Web',
                              sub: 'www.facebook.com — Desktop layout',
                              selected: _surface == FbSurface.web,
                              onTap: () => syncState(() {
                                _surface = FbSurface.web;
                                _rebuildSlots();
                              }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Active Parallel Windows (Simultaneous Slots)',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [1, 2, 4, 6, 8, 10].map((n) {
                          final active = _slotCount == n;
                          return ChoiceChip(
                            label: Text('${n}x'),
                            selected: active,
                            selectedColor: const Color(0xFF10B981),
                            onSelected: (_) => syncState(() {
                              _slotCount = n;
                              _rebuildSlots();
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        '2. Language & Account Password',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: ['Auto ISO', 'English', 'বাংলা', 'Indo', 'العربية']
                            .map((lang) {
                          return ChoiceChip(
                            label: Text(lang),
                            selected: _languageMode == lang,
                            selectedColor: const Color(0xFF2563EB),
                            onSelected: (_) =>
                                syncState(() => _languageMode = lang),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text(
                                  'Auto Random Password',
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  _autoPassword
                                      ? 'প্রতিটি অ্যাকাউন্টে আলাদা র‍্যান্ডম পাসওয়ার্ড বসবে'
                                      : 'নিচের ম্যানুয়াল পাসওয়ার্ড ব্যবহার হবে',
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                                value: _autoPassword,
                                onChanged: (v) =>
                                    syncState(() => _autoPassword = v),
                              ),
                              if (!_autoPassword)
                                TextField(
                                  controller: _manualPassCtrl,
                                  style: const TextStyle(color: Colors.black87),
                                  decoration: const InputDecoration(
                                    labelText: 'Manual Password',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                ),
                            ],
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

  Widget _buildNumbersContent(
    void Function(VoidCallback) syncState,
    int pending,
    int running,
    int done,
    int failed,
  ) {
    final filtered = _queue.where((q) {
      if (_queueFilter == 'Pending') return q.status == QueueStatus.pending;
      if (_queueFilter == 'Active') return q.status == QueueStatus.running;
      if (_queueFilter == 'Done') return q.status == QueueStatus.done;
      if (_queueFilter == 'Failed') return q.status == QueueStatus.failed;
      return true;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          // Left: Add Numbers Box
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add Numbers (10 / 20 / 50 / 100+)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: TextField(
                    controller: _bulkNumbersCtrl,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: '+393236807118\n+8801712345678\n+12025550199',
                      filled: true,
                      fillColor: const Color(0xFF0B101B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => syncState(_addNumbersToQueue),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Queue'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Right: Queue List
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Queue (${_queue.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    TextButton(
                      onPressed: () => syncState(() => _queue.clear()),
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Colors.redAccent, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    _miniTag('$pending Pending', Colors.blue),
                    _miniTag('$running Running', Colors.orange),
                    _miniTag('$done Done', Colors.green),
                    _miniTag('$failed Failed', Colors.red),
                  ],
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Pending', 'Active', 'Done', 'Failed']
                        .map((f) => Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: ChoiceChip(
                                label: Text(f, style: const TextStyle(fontSize: 11)),
                                selected: _queueFilter == f,
                                onSelected: (_) =>
                                    syncState(() => _queueFilter = f),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      final color = item.status == QueueStatus.done
                          ? Colors.green
                          : item.status == QueueStatus.failed
                              ? Colors.redAccent
                              : item.status == QueueStatus.running
                                  ? Colors.orange
                                  : Colors.blueAccent;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${i + 1}. ${item.phone}',
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _miniTag(item.iso, Colors.indigo),
                            const SizedBox(width: 4),
                            _miniTag(item.status.name.toUpperCase(), color),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: Colors.redAccent,
                              ),
                              onPressed: () =>
                                  syncState(() => _queue.remove(item)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsContent(void Function(VoidCallback) syncState) {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: _slots.length,
      itemBuilder: (_, i) {
        final s = _slots[i];
        return Card(
          color: const Color(0xFF1E293B),
          child: ListTile(
            dense: true,
            title: Text(
              'Slot #${s.index} • ${s.currentNumber?.phone ?? "No Number"}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Name: ${s.fullName.isEmpty ? "-" : s.fullName} | Pass: ${s.password.isEmpty ? "-" : s.password}\nStatus: ${s.statusText} | Resend: ${s.resendCount}/$_otpResendLimit',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.skip_next, color: Colors.amber),
              tooltip: 'Next Number',
              onPressed: () async {
                await _finishSlot(s, success: false, reason: 'Manual skip');
                syncState(() {});
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildAccountsContent() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Completed (${_accounts.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final text = _accounts
                      .map((a) =>
                          '${a.phone} | ${a.fullName} | ${a.dob} | ${a.password} | ${a.iso}')
                      .join('\n');
                  Clipboard.setData(ClipboardData(text: text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('সব অ্যাকাউন্ট কপি হয়েছে')),
                  );
                },
                icon: const Icon(Icons.copy, size: 14),
                label: const Text('Copy All', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: _accounts.length,
            itemBuilder: (_, i) {
              final a = _accounts[i];
              return Card(
                color: const Color(0xFF1E293B),
                child: ListTile(
                  dense: true,
                  title: Text('${a.phone} (${a.iso})'),
                  subtitle: Text('${a.fullName} | ${a.dob} | ${a.password}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 16),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                        text: '${a.phone} | ${a.fullName} | ${a.dob} | ${a.password}',
                      ));
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _modeCard({
    required String title,
    required String sub,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: selected ? const Color(0xFF2563EB) : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sub,
              style: const TextStyle(color: Colors.black54, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String label,
    String? badge,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1D4ED8) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
            ),
            if (badge != null)
              Text(
                badge,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
          ],
        ),
      ),
    );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(45),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(140)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final columns = _slotCount == 1
        ? 1
        : isLandscape
            ? (_slotCount <= 2 ? 2 : (_slotCount <= 6 ? 3 : 5))
            : 2;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Control Bar matching Screenshot 2
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: const Color(0xFF111827),
              child: Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _openControlSettings,
                    icon: const Icon(Icons.settings, size: 15),
                    label: const Text('Settings', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton.icon(
                    onPressed: _isRunning ? _stopAutomation : _startAutomation,
                    icon: Icon(
                      _isRunning ? Icons.stop : Icons.star,
                      size: 15,
                      color: Colors.amber,
                    ),
                    label: Text(
                      _isRunning ? 'STOP' : 'START',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F2937),
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.amber),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _miniTag(
                    _surface == FbSurface.lite ? 'Lite' : 'Web',
                    Colors.redAccent,
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: _clearAllSessions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Clear', style: TextStyle(fontSize: 12)),
                  ),
                  const Spacer(),
                  Text(
                    'Q:${_queue.where((e) => e.status == QueueStatus.pending).length} | Done:${_accounts.length}',
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Multi-Browser Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(4),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                  childAspectRatio: isLandscape ? 0.85 : 0.65,
                ),
                itemCount: _slots.length,
                itemBuilder: (_, idx) {
                  final s = _slots[idx];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Container(
                          height: 24,
                          color: const Color(0xFF1E293B),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              Text(
                                '#${s.index}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  s.statusText,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => s.controller.reload(),
                                child: const Icon(
                                  Icons.refresh,
                                  size: 13,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () => _finishSlot(
                                  s,
                                  success: false,
                                  reason: 'Skipped',
                                ),
                                child: const Icon(
                                  Icons.skip_next,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: WebViewWidget(controller: s.controller)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
