import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:home_widget/home_widget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri_app/data/cities.dart';
import 'dart:async';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  HijriCalendar.setLocal('ar');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'التاريخ الهجري ومواقيت الصلاة',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'SA')],
      locale: const Locale('ar', 'SA'),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal,
          secondary: Colors.amber,
        ),
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class PrayerInfo {
  final String currentPrayerName;
  final String nextPrayerName;
  final String nextPrayerTimeStr;
  final Duration timeRemaining;
  final Map<String, DateTime> times;

  PrayerInfo({
    required this.currentPrayerName,
    required this.nextPrayerName,
    required this.nextPrayerTimeStr,
    required this.timeRemaining,
    required this.times,
  });
}

class _MyHomePageState extends State<MyHomePage> with SingleTickerProviderStateMixin {
  int _currentTab = 0;
  String _hijriDateText = "جاري الحساب...";
  
  // إعدادات الموقع والحساب
  bool _isLoadingSettings = true;
  bool _isGps = false;
  bool _isFetchingGps = false;
  int _selectedCountryIndex = 0;
  int _selectedCityIndex = 0;
  int _selectedMethodIndex = 0; // الافتراضي: أم القرى
  
  double _gpsLatitude = 24.7136;
  double _gpsLongitude = 46.6753;
  String _gpsCityName = "الرياض";

  Timer? _timer;
  late AnimationController _pulseController;

  final List<Map<String, dynamic>> _calculationMethods = [
    {"nameAr": "أم القرى (مكة المكرمة)", "method": CalculationMethod.umm_al_qura},
    {"nameAr": "الهيئة المصرية العامة للمساحة", "method": CalculationMethod.egyptian},
    {"nameAr": "رابطة العالم الإسلامي", "method": CalculationMethod.muslim_world_league},
    {"nameAr": "جامعة العلوم الإسلامية بكراتشي", "method": CalculationMethod.karachi},
    {"nameAr": "الجمعية الإسلامية لأمريكا الشمالية (ISNA)", "method": CalculationMethod.north_america},
    {"nameAr": "دبي", "method": CalculationMethod.dubai},
    {"nameAr": "الكويت", "method": CalculationMethod.kuwait},
    {"nameAr": "قطر", "method": CalculationMethod.qatar},
    {"nameAr": "سنغافورة", "method": CalculationMethod.singapore},
    {"nameAr": "تركيا", "method": CalculationMethod.turkey},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _loadSettingsAndSync();
    
    // مؤقت التحديث الحي للعداد التنازلي كل ثانية
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          // تحديث التاريخ الهجري للتأكد من دقته عند منتصف الليل
          _updateHijriTextOnly();
        });
        // فحص ومزامنة الودجت تلقائياً إذا تغيرت الصلاة القادمة
        final info = _getPrayerInfo();
        _checkAndSyncWidget(info);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  // جلب إحداثيات الموقع الحالي
  double get _latitude {
    if (_isGps) return _gpsLatitude;
    return countriesDatabase[_selectedCountryIndex].cities[_selectedCityIndex].latitude;
  }

  double get _longitude {
    if (_isGps) return _gpsLongitude;
    return countriesDatabase[_selectedCountryIndex].cities[_selectedCityIndex].longitude;
  }

  String get _locationName {
    if (_isGps) {
      final closest = _findClosestCity(_gpsLatitude, _gpsLongitude);
      if (closest != null) {
        return "${closest.nameAr} (GPS)";
      }
      return "$_gpsCityName (GPS)";
    }
    final country = countriesDatabase[_selectedCountryIndex];
    final city = country.cities[_selectedCityIndex];
    return "${city.nameAr}، ${country.nameAr}";
  }

  // البحث عن أقرب مدينة مخزنة بناءً على الإحداثيات
  City? _findClosestCity(double lat, double lng) {
    City? closestCity;
    double minDistance = double.infinity;
    for (var country in countriesDatabase) {
      for (var city in country.cities) {
        final dx = city.latitude - lat;
        final dy = city.longitude - lng;
        final distance = dx * dx + dy * dy;
        if (distance < minDistance) {
          minDistance = distance;
          closestCity = city;
        }
      }
    }
    // إرجاعها فقط إذا كانت المسافة معقولة (أقل من 2 درجة تقريباً)
    if (minDistance < 4.0) {
      return closestCity;
    }
    return null;
  }

  Future<void> _loadSettingsAndSync() async {
    try {
      final locationType = await HomeWidget.getWidgetData<String>('setting_location_type') ?? 'manual';
      final countryIndex = await HomeWidget.getWidgetData<int>('setting_country_index') ?? 0;
      final cityIndex = await HomeWidget.getWidgetData<int>('setting_city_index') ?? 0;
      final methodIndex = await HomeWidget.getWidgetData<int>('setting_method_index') ?? 0;
      final gpsLat = await HomeWidget.getWidgetData<double>('setting_gps_lat') ?? 24.7136;
      final gpsLng = await HomeWidget.getWidgetData<double>('setting_gps_lng') ?? 46.6753;
      final gpsCity = await HomeWidget.getWidgetData<String>('setting_gps_city') ?? 'الرياض';

      setState(() {
        _isGps = locationType == 'gps';
        _selectedCountryIndex = countryIndex;
        _selectedCityIndex = cityIndex;
        _selectedMethodIndex = methodIndex;
        _gpsLatitude = gpsLat;
        _gpsLongitude = gpsLng;
        _gpsCityName = gpsCity;
        _isLoadingSettings = false;
      });

      _updateHijriTextOnly();
      _syncAllWidgets();
    } catch (e) {
      debugPrint("خطأ في تحميل الإعدادات: $e");
      setState(() {
        _isLoadingSettings = false;
      });
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    try {
      if (value is String) {
        await HomeWidget.saveWidgetData<String>(key, value);
      } else if (value is int) {
        await HomeWidget.saveWidgetData<int>(key, value);
      } else if (value is double) {
        await HomeWidget.saveWidgetData<double>(key, value);
      } else if (value is bool) {
        await HomeWidget.saveWidgetData<bool>(key, value);
      }
    } catch (e) {
      debugPrint("خطأ في حفظ الإعداد: $e");
    }
  }

  void _updateHijriTextOnly() {
    var today = HijriCalendar.now();
    String formattedDate = "${today.hDay} ${today.longMonthName} ${today.hYear} هـ";
    if (_hijriDateText != formattedDate) {
      setState(() {
        _hijriDateText = formattedDate;
      });
    }
  }

  // تحديث الودجت يدوياً أو عند التغيير
  Future<void> _syncAllWidgets() async {
    _updateHijriTextOnly();
    final info = _getPrayerInfo();
    await _syncWidget(info);
  }

  String _lastWidgetNextPrayer = "";
  String _lastWidgetLocation = "";

  void _checkAndSyncWidget(PrayerInfo info) {
    final loc = _locationName;
    if (info.nextPrayerName != _lastWidgetNextPrayer || loc != _lastWidgetLocation) {
      _lastWidgetNextPrayer = info.nextPrayerName;
      _lastWidgetLocation = loc;
      _syncWidget(info);
    }
  }

  Future<void> _syncWidget(PrayerInfo info) async {
    var today = HijriCalendar.now();
    String hijriDateStr = "${today.hDay} ${today.longMonthName} ${today.hYear} هـ";

    await _updateWidgetData(
      locationName: _locationName,
      hijriDate: hijriDateStr,
      nextName: info.nextPrayerName,
      nextTime: info.nextPrayerTimeStr,
      fajr: _formatTimeWithoutPeriod(info.times["Fajr"]!),
      dhuhr: _formatTimeWithoutPeriod(info.times["Dhuhr"]!),
      asr: _formatTimeWithoutPeriod(info.times["Asr"]!),
      maghrib: _formatTimeWithoutPeriod(info.times["Maghrib"]!),
      isha: _formatTimeWithoutPeriod(info.times["Isha"]!),
    );
  }

  Future<void> _updateWidgetData({
    required String locationName,
    required String hijriDate,
    required String nextName,
    required String nextTime,
    required String fajr,
    required String dhuhr,
    required String asr,
    required String maghrib,
    required String isha,
  }) async {
    try {
      await HomeWidget.saveWidgetData<String>('location_name_key', locationName);
      await HomeWidget.saveWidgetData<String>('prayer_hijri_date_key', hijriDate);
      await HomeWidget.saveWidgetData<String>('prayer_next_name_key', nextName);
      await HomeWidget.saveWidgetData<String>('prayer_next_time_key', nextTime);
      await HomeWidget.saveWidgetData<String>('prayer_fajr_key', fajr);
      await HomeWidget.saveWidgetData<String>('prayer_dhuhr_key', dhuhr);
      await HomeWidget.saveWidgetData<String>('prayer_asr_key', asr);
      await HomeWidget.saveWidgetData<String>('prayer_maghrib_key', maghrib);
      await HomeWidget.saveWidgetData<String>('prayer_isha_key', isha);
      
      // تحديث التاريخ الهجري للودجت الأول أيضاً
      await HomeWidget.saveWidgetData<String>('hijri_date_key', hijriDate);

      // طلب تحديث الودجتات من النظام
      await HomeWidget.updateWidget(androidName: 'HijriWidgetProvider');
      await HomeWidget.updateWidget(androidName: 'PrayerWidgetProvider');
    } catch (e) {
      debugPrint("خطأ في مزامنة الودجت: $e");
    }
  }

  // الحصول على الإعدادات الفلكية لحساب الأوقات
  CalculationParameters _getCalculationParameters(int index) {
    final method = _calculationMethods[index]["method"] as CalculationMethod;
    return method.getParameters();
  }

  // حساب مواقيت الصلاة بناءً على الإحداثيات الحالية وطريقة الحساب
  PrayerInfo _getPrayerInfo() {
    final currentLat = _latitude;
    final currentLng = _longitude;
    final params = _getCalculationParameters(_selectedMethodIndex);
    
    final now = DateTime.now();
    final coordinates = Coordinates(currentLat, currentLng);
    final dateComponents = DateComponents.from(now);
    
    final prayerTimes = PrayerTimes(coordinates, dateComponents, params);
    
    final Map<String, DateTime> times = {
      "Fajr": prayerTimes.fajr,
      "Sunrise": prayerTimes.sunrise,
      "Dhuhr": prayerTimes.dhuhr,
      "Asr": prayerTimes.asr,
      "Maghrib": prayerTimes.maghrib,
      "Isha": prayerTimes.isha,
    };
    
    String currentPrayerName = "";
    String nextPrayerName = "";
    DateTime nextPrayerTime = now;
    
    final next = prayerTimes.nextPrayer();
    final current = prayerTimes.currentPrayer();
    
    if (next == Prayer.none) {
      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowPrayers = PrayerTimes(coordinates, DateComponents.from(tomorrow), params);
      nextPrayerName = "الفجر";
      nextPrayerTime = tomorrowPrayers.fajr;
      currentPrayerName = "العشاء";
    } else if (current == Prayer.none) {
      nextPrayerName = "الفجر";
      nextPrayerTime = prayerTimes.fajr;
      currentPrayerName = "العشاء";
    } else {
      nextPrayerName = _getPrayerNameAr(next);
      nextPrayerTime = prayerTimes.timeForPrayer(next) ?? now;
      currentPrayerName = _getPrayerNameAr(current);
    }
    
    final timeRemaining = nextPrayerTime.difference(now);
    
    return PrayerInfo(
      currentPrayerName: currentPrayerName,
      nextPrayerName: nextPrayerName,
      nextPrayerTimeStr: _formatTime(nextPrayerTime),
      timeRemaining: timeRemaining,
      times: times,
    );
  }

  String _getPrayerNameAr(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return "الفجر";
      case Prayer.sunrise:
        return "الشروق";
      case Prayer.dhuhr:
        return "الظهر";
      case Prayer.asr:
        return "العصر";
      case Prayer.maghrib:
        return "المغرب";
      case Prayer.isha:
        return "العشاء";
      default:
        return "الفجر";
    }
  }

  String _formatTime(DateTime time) {
    final localTime = time.toLocal();
    final hour = localTime.hour;
    final minute = localTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? "م" : "ص";
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return "${hour12.toString().padLeft(2, '0')}:$minute $period";
  }

  String _formatTimeWithoutPeriod(DateTime time) {
    final localTime = time.toLocal();
    final hour = localTime.hour;
    final minute = localTime.minute.toString().padLeft(2, '0');
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return "${hour12.toString().padLeft(2, '0')}:$minute";
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00:00";
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return "$hours:$minutes:$seconds";
  }

  String _formatGregorianArabic(DateTime date) {
    final weekdays = ["الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت", "الأحد"];
    final months = [
      "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
      "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"
    ];
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return "$weekday، ${date.day} $month ${date.year}";
  }

  // تفعيل الـ GPS وجلب الموقع الحالي
  Future<void> _fetchGpsLocation() async {
    setState(() {
      _isFetchingGps = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception("خدمات الموقع الجغرافي (GPS) مغلقة.");
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception("تم رفض صلاحية الوصول للموقع الجغرافي.");
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception("صلاحية الموقع مرفوضة دائماً. يرجى تفعيلها من إعدادات الجوال.");
      }

      final position = await Geolocator.getCurrentPosition();

      setState(() {
        _gpsLatitude = position.latitude;
        _gpsLongitude = position.longitude;
        _isGps = true;
        _isFetchingGps = false;
      });

      // حفظ الإعدادات محلياً
      await _saveSetting('setting_location_type', 'gps');
      await _saveSetting('setting_gps_lat', position.latitude);
      await _saveSetting('setting_gps_lng', position.longitude);

      final closest = _findClosestCity(position.latitude, position.longitude);
      if (closest != null) {
        setState(() {
          _gpsCityName = closest.nameAr;
        });
        await _saveSetting('setting_gps_city', closest.nameAr);
      }

      _syncAllWidgets();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("تم تحديد موقعك بنجاح: $_locationName"),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      setState(() {
        _isFetchingGps = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingSettings) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.teal),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _currentTab == 0 ? 'التاريخ الهجري' : 'مواقيت الصلاة',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _currentTab == 0 ? _buildHijriTab() : _buildPrayerTab(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (index) {
            setState(() {
              _currentTab = index;
            });
          },
          backgroundColor: Colors.white,
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey[400],
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_rounded),
              activeIcon: Icon(Icons.calendar_month_rounded),
              label: 'التاريخ الهجري',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.access_time_rounded),
              activeIcon: Icon(Icons.access_time_filled_rounded),
              label: 'مواقيت الصلاة',
            ),
          ],
        ),
      ),
    );
  }

  // واجهة تبويب التاريخ الهجري
  Widget _buildHijriTab() {
    final today = HijriCalendar.now();
    return SingleChildScrollView(
      key: const ValueKey('hijri_tab'),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // كرت التاريخ الهجري بتصميم فاخر
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade800, Colors.teal.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 48),
                ),
                const SizedBox(height: 24),
                Text(
                  'التاريخ الهجري الحالي',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.teal.shade100,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _hijriDateText,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade900.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatGregorianArabic(DateTime.now()),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // كرت تفاصيل الشهر الهجري الحالي
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      "${today.hDay}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "اليوم من شهر ${today.longMonthName}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "السنة الهجرية: ${today.hYear} هـ",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // زر المزامنة مع الودجت
          ElevatedButton.icon(
            onPressed: () async {
              await _syncAllWidgets();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث التطبيقات المصغرة (Widgets) بنجاح!'),
                  backgroundColor: Colors.teal,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              elevation: 3,
              shadowColor: Colors.teal.withValues(alpha: 0.3),
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            icon: const Icon(Icons.sync_rounded),
            label: const Text(
              'مزامنة وتحديث الودجت',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // واجهة تبويب مواقيت الصلاة
  Widget _buildPrayerTab() {
    final info = _getPrayerInfo();
    
    return SingleChildScrollView(
      key: const ValueKey('prayer_tab'),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // كرت عرض الموقع الحالي والتحكم
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.location_on_rounded, color: Colors.teal, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _locationName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isGps 
                          ? "إحداثيات: Lat ${_gpsLatitude.toStringAsFixed(4)}, Lng ${_gpsLongitude.toStringAsFixed(4)}"
                          : "تحديد موقع يدوي",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _isFetchingGps ? null : _fetchGpsLocation,
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.teal,
                    backgroundColor: Colors.teal.withValues(alpha: 0.08),
                  ),
                  icon: _isFetchingGps 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.teal, strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // كرت الصلاة القادمة والعداد التنازلي التفاعلي
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade900, Colors.teal.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withValues(alpha: 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // نقطة نابضة تفاعلية
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.amber.withValues(alpha: _pulseController.value),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withValues(alpha: 0.5),
                                blurRadius: 10 * _pulseController.value,
                                spreadRadius: 3 * _pulseController.value,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "الصلاة القادمة",
                      style: TextStyle(
                        color: Colors.teal.shade100,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  info.nextPrayerName,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "في تمام الساعة: ${info.nextPrayerTimeStr}",
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "الوقت المتبقي",
                        style: TextStyle(
                          color: Colors.teal.shade100,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDuration(info.timeRemaining),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // قائمة مواقيت الصلاة لليوم
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Text(
                  "مواقيت الصلاة اليوم",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              _buildPrayerRowItem("الفجر", info.times["Fajr"]!, info.currentPrayerName == "الفجر", Icons.wb_twilight_rounded),
              _buildPrayerRowItem("الشروق", info.times["Sunrise"]!, info.currentPrayerName == "الشروق", Icons.wb_sunny_outlined),
              _buildPrayerRowItem("الظهر", info.times["Dhuhr"]!, info.currentPrayerName == "الظهر", Icons.wb_sunny_rounded),
              _buildPrayerRowItem("العصر", info.times["Asr"]!, info.currentPrayerName == "العصر", Icons.brightness_6_rounded),
              _buildPrayerRowItem("المغرب", info.times["Maghrib"]!, info.currentPrayerName == "المغرب", Icons.brightness_4_rounded),
              _buildPrayerRowItem("العشاء", info.times["Isha"]!, info.currentPrayerName == "العشاء", Icons.nights_stay_rounded),
            ],
          ),
          const SizedBox(height: 24),

          // كرت التحكم في الموقع يدوياً وإعدادات طريقة الحساب
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.settings_rounded, color: Colors.teal, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      "خيارات وإعدادات الحساب",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),

                // خيار استخدام GPS أو يدوي
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "استخدام الموقع الجغرافي (GPS)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                    ),
                    Switch(
                      value: _isGps,
                      activeColor: Colors.teal,
                      onChanged: (val) async {
                        if (val) {
                          await _fetchGpsLocation();
                        } else {
                          setState(() {
                            _isGps = false;
                          });
                          await _saveSetting('setting_location_type', 'manual');
                          _syncAllWidgets();
                        }
                      },
                    ),
                  ],
                ),

                // قوائم اختيار الدولة والمدينة يدوياً
                if (!_isGps) ...[
                  const SizedBox(height: 16),
                  const Text(
                    "اختيار الدولة والمدينة يدوياً",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  
                  // قائمة الدولة
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: _selectedCountryIndex,
                        onChanged: (val) async {
                          if (val != null) {
                            setState(() {
                              _selectedCountryIndex = val;
                              _selectedCityIndex = 0; // إعادة تعيين المدينة إلى الأولى
                            });
                            await _saveSetting('setting_country_index', val);
                            await _saveSetting('setting_city_index', 0);
                            _syncAllWidgets();
                          }
                        },
                        items: List.generate(
                          countriesDatabase.length,
                          (index) => DropdownMenuItem(
                            value: index,
                            child: Text(
                              countriesDatabase[index].nameAr,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // قائمة المدينة
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: _selectedCityIndex,
                        onChanged: (val) async {
                          if (val != null) {
                            setState(() {
                              _selectedCityIndex = val;
                            });
                            await _saveSetting('setting_city_index', val);
                            _syncAllWidgets();
                          }
                        },
                        items: List.generate(
                          countriesDatabase[_selectedCountryIndex].cities.length,
                          (index) => DropdownMenuItem(
                            value: index,
                            child: Text(
                              countriesDatabase[_selectedCountryIndex].cities[index].nameAr,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                const Text(
                  "طريقة الحساب الفلكية",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 8),

                // طريقة الحساب
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: _selectedMethodIndex,
                      onChanged: (val) async {
                        if (val != null) {
                          setState(() {
                            _selectedMethodIndex = val;
                          });
                          await _saveSetting('setting_method_index', val);
                          _syncAllWidgets();
                        }
                      },
                      items: List.generate(
                        _calculationMethods.length,
                        (index) => DropdownMenuItem(
                          value: index,
                          child: Text(
                            _calculationMethods[index]["nameAr"],
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ودجت صف الصلاة الواحدة في جدول المواقيت اليومية
  Widget _buildPrayerRowItem(String name, DateTime time, bool isActive, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: isActive ? Colors.teal.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? Colors.teal : Colors.grey.shade100,
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive 
          ? [
              BoxShadow(
                color: Colors.teal.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ]
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.01),
                blurRadius: 5,
                offset: const Offset(0, 2),
              )
            ],
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isActive ? Colors.teal : Colors.grey[400],
            size: 24,
          ),
          const SizedBox(width: 16),
          Text(
            name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isActive ? FontWeight.bold : FontWeight.bold,
              color: isActive ? Colors.teal : Colors.black87,
            ),
          ),
          const Spacer(),
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "الآن",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Text(
            _formatTime(time),
            style: TextStyle(
              fontSize: 15,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? Colors.teal : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
