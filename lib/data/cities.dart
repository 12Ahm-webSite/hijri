class City {
  final String nameAr;
  final String nameEn;
  final double latitude;
  final double longitude;
  final String timezone;

  const City({
    required this.nameAr,
    required this.nameEn,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });
}

class Country {
  final String nameAr;
  final String nameEn;
  final List<City> cities;

  const Country({
    required this.nameAr,
    required this.nameEn,
    required this.cities,
  });
}

const List<Country> countriesDatabase = [
  Country(
    nameAr: "المملكة العربية السعودية",
    nameEn: "Saudi Arabia",
    cities: [
      City(nameAr: "الرياض", nameEn: "Riyadh", latitude: 24.7136, longitude: 46.6753, timezone: "Asia/Riyadh"),
      City(nameAr: "مكة المكرمة", nameEn: "Makkah", latitude: 21.3891, longitude: 39.8579, timezone: "Asia/Riyadh"),
      City(nameAr: "المدينة المنورة", nameEn: "Madinah", latitude: 24.5247, longitude: 39.5692, timezone: "Asia/Riyadh"),
      City(nameAr: "جدة", nameEn: "Jeddah", latitude: 21.5433, longitude: 39.1728, timezone: "Asia/Riyadh"),
      City(nameAr: "الدمام", nameEn: "Dammam", latitude: 26.4207, longitude: 50.0888, timezone: "Asia/Riyadh"),
      City(nameAr: "أبها", nameEn: "Abha", latitude: 18.2160, longitude: 42.5053, timezone: "Asia/Riyadh"),
      City(nameAr: "تبوك", nameEn: "Tabuk", latitude: 28.3998, longitude: 36.5683, timezone: "Asia/Riyadh"),
    ],
  ),
  Country(
    nameAr: "جمهورية مصر العربية",
    nameEn: "Egypt",
    cities: [
      City(nameAr: "القاهرة", nameEn: "Cairo", latitude: 30.0444, longitude: 31.2357, timezone: "Africa/Cairo"),
      City(nameAr: "الإسكندرية", nameEn: "Alexandria", latitude: 31.2001, longitude: 29.9187, timezone: "Africa/Cairo"),
      City(nameAr: "الجيزة", nameEn: "Giza", latitude: 30.0131, longitude: 31.2089, timezone: "Africa/Cairo"),
      City(nameAr: "أسوان", nameEn: "Aswan", latitude: 24.0889, longitude: 32.8998, timezone: "Africa/Cairo"),
      City(nameAr: "المنصورة", nameEn: "Mansoura", latitude: 31.0409, longitude: 31.3785, timezone: "Africa/Cairo"),
      City(nameAr: "أسيوط", nameEn: "Asyut", latitude: 27.1810, longitude: 31.1837, timezone: "Africa/Cairo"),
    ],
  ),
  Country(
    nameAr: "الإمارات العربية المتحدة",
    nameEn: "United Arab Emirates",
    cities: [
      City(nameAr: "أبوظبي", nameEn: "Abu Dhabi", latitude: 24.4539, longitude: 54.3773, timezone: "Asia/Dubai"),
      City(nameAr: "دبي", nameEn: "Dubai", latitude: 25.2048, longitude: 55.2708, timezone: "Asia/Dubai"),
      City(nameAr: "الشارقة", nameEn: "Sharjah", latitude: 25.3463, longitude: 55.4209, timezone: "Asia/Dubai"),
      City(nameAr: "العين", nameEn: "Al Ain", latitude: 24.1302, longitude: 55.8023, timezone: "Asia/Dubai"),
    ],
  ),
  Country(
    nameAr: "الكويت",
    nameEn: "Kuwait",
    cities: [
      City(nameAr: "الكويت", nameEn: "Kuwait City", latitude: 29.3759, longitude: 47.9774, timezone: "Asia/Kuwait"),
      City(nameAr: "الجهراء", nameEn: "Al Jahra", latitude: 29.3375, longitude: 47.6581, timezone: "Asia/Kuwait"),
    ],
  ),
  Country(
    nameAr: "قطر",
    nameEn: "Qatar",
    cities: [
      City(nameAr: "الدوحة", nameEn: "Doha", latitude: 25.2854, longitude: 51.5310, timezone: "Asia/Qatar"),
      City(nameAr: "الريان", nameEn: "Al Rayyan", latitude: 25.2975, longitude: 51.4225, timezone: "Asia/Qatar"),
    ],
  ),
  Country(
    nameAr: "البحرين",
    nameEn: "Bahrain",
    cities: [
      City(nameAr: "المنامة", nameEn: "Manama", latitude: 26.2285, longitude: 50.5860, timezone: "Asia/Bahrain"),
      City(nameAr: "المحرق", nameEn: "Muharraq", latitude: 26.2572, longitude: 50.6119, timezone: "Asia/Bahrain"),
    ],
  ),
  Country(
    nameAr: "سلطنة عمان",
    nameEn: "Oman",
    cities: [
      City(nameAr: "مسقط", nameEn: "Muscat", latitude: 23.5859, longitude: 58.4059, timezone: "Asia/Muscat"),
      City(nameAr: "صلالة", nameEn: "Salalah", latitude: 17.0151, longitude: 54.0924, timezone: "Asia/Muscat"),
      City(nameAr: "نزوى", nameEn: "Nizwa", latitude: 22.9333, longitude: 57.5333, timezone: "Asia/Muscat"),
    ],
  ),
  Country(
    nameAr: "الأردن",
    nameEn: "Jordan",
    cities: [
      City(nameAr: "عمان", nameEn: "Amman", latitude: 31.9454, longitude: 35.9284, timezone: "Asia/Amman"),
      City(nameAr: "إربد", nameEn: "Irbid", latitude: 32.5568, longitude: 35.8469, timezone: "Asia/Amman"),
      City(nameAr: "الزرقاء", nameEn: "Al-Zarqa", latitude: 32.0608, longitude: 36.0942, timezone: "Asia/Amman"),
      City(nameAr: "العقبة", nameEn: "Aqaba", latitude: 29.5267, longitude: 35.0078, timezone: "Asia/Amman"),
    ],
  ),
  Country(
    nameAr: "فلسطين",
    nameEn: "Palestine",
    cities: [
      City(nameAr: "القدس", nameEn: "Jerusalem", latitude: 31.7683, longitude: 35.2137, timezone: "Asia/Jerusalem"),
      City(nameAr: "غزة", nameEn: "Gaza", latitude: 31.5000, longitude: 34.4667, timezone: "Asia/Jerusalem"),
      City(nameAr: "رام الله", nameEn: "Ramallah", latitude: 31.9029, longitude: 35.2033, timezone: "Asia/Jerusalem"),
      City(nameAr: "نابلس", nameEn: "Nablus", latitude: 32.2211, longitude: 35.2544, timezone: "Asia/Jerusalem"),
      City(nameAr: "الخليل", nameEn: "Hebron", latitude: 31.5292, longitude: 35.0938, timezone: "Asia/Jerusalem"),
    ],
  ),
  Country(
    nameAr: "العراق",
    nameEn: "Iraq",
    cities: [
      City(nameAr: "بغداد", nameEn: "Baghdad", latitude: 33.3152, longitude: 44.3661, timezone: "Asia/Baghdad"),
      City(nameAr: "البصرة", nameEn: "Basra", latitude: 30.5081, longitude: 47.7835, timezone: "Asia/Baghdad"),
      City(nameAr: "أربيل", nameEn: "Erbil", latitude: 36.1901, longitude: 44.0089, timezone: "Asia/Baghdad"),
      City(nameAr: "الموصل", nameEn: "Mosul", latitude: 36.3350, longitude: 43.1189, timezone: "Asia/Baghdad"),
    ],
  ),
  Country(
    nameAr: "اليمن",
    nameEn: "Yemen",
    cities: [
      City(nameAr: "صنعاء", nameEn: "Sanaa", latitude: 15.3694, longitude: 44.1910, timezone: "Asia/Aden"),
      City(nameAr: "عدن", nameEn: "Aden", latitude: 12.7855, longitude: 45.0186, timezone: "Asia/Aden"),
      City(nameAr: "تعز", nameEn: "Taiz", latitude: 13.5795, longitude: 44.0205, timezone: "Asia/Aden"),
      City(nameAr: "الحديدة", nameEn: "Hodeidah", latitude: 14.7979, longitude: 42.9530, timezone: "Asia/Aden"),
    ],
  ),
  Country(
    nameAr: "سوريا",
    nameEn: "Syria",
    cities: [
      City(nameAr: "دمشق", nameEn: "Damascus", latitude: 33.5138, longitude: 36.2765, timezone: "Asia/Damascus"),
      City(nameAr: "حلب", nameEn: "Aleppo", latitude: 36.2021, longitude: 37.1343, timezone: "Asia/Damascus"),
      City(nameAr: "حمص", nameEn: "Homs", latitude: 34.7324, longitude: 36.7137, timezone: "Asia/Damascus"),
      City(nameAr: "اللاذقية", nameEn: "Latakia", latitude: 35.5312, longitude: 35.7908, timezone: "Asia/Damascus"),
    ],
  ),
  Country(
    nameAr: "لبنان",
    nameEn: "Lebanon",
    cities: [
      City(nameAr: "بيروت", nameEn: "Beirut", latitude: 33.8938, longitude: 35.5018, timezone: "Asia/Beirut"),
      City(nameAr: "طرابلس", nameEn: "Tripoli", latitude: 34.4367, longitude: 35.8497, timezone: "Asia/Beirut"),
      City(nameAr: "صيدا", nameEn: "Sidon", latitude: 33.5631, longitude: 35.3731, timezone: "Asia/Beirut"),
    ],
  ),
  Country(
    nameAr: "المملكة المغربية",
    nameEn: "Morocco",
    cities: [
      City(nameAr: "الرباط", nameEn: "Rabat", latitude: 34.0209, longitude: -6.8416, timezone: "Africa/Casablanca"),
      City(nameAr: "الدار البيضاء", nameEn: "Casablanca", latitude: 33.5731, longitude: -7.5898, timezone: "Africa/Casablanca"),
      City(nameAr: "مراكش", nameEn: "Marrakech", latitude: 31.6295, longitude: -7.9811, timezone: "Africa/Casablanca"),
      City(nameAr: "فاس", nameEn: "Fez", latitude: 34.0181, longitude: -5.0078, timezone: "Africa/Casablanca"),
      City(nameAr: "طنجة", nameEn: "Tangier", latitude: 35.7595, longitude: -5.8340, timezone: "Africa/Casablanca"),
    ],
  ),
  Country(
    nameAr: "تونس",
    nameEn: "Tunisia",
    cities: [
      City(nameAr: "تونس", nameEn: "Tunis", latitude: 36.8065, longitude: 10.1815, timezone: "Africa/Tunis"),
      City(nameAr: "صفاقس", nameEn: "Sfax", latitude: 34.7400, longitude: 10.7600, timezone: "Africa/Tunis"),
      City(nameAr: "سوسة", nameEn: "Sousse", latitude: 35.8256, longitude: 10.6369, timezone: "Africa/Tunis"),
    ],
  ),
  Country(
    nameAr: "الجزائر",
    nameEn: "Algeria",
    cities: [
      City(nameAr: "الجزائر", nameEn: "Algiers", latitude: 36.7538, longitude: 3.0588, timezone: "Africa/Algiers"),
      City(nameAr: "وهران", nameEn: "Oran", latitude: 35.6971, longitude: -0.6308, timezone: "Africa/Algiers"),
      City(nameAr: "قسنطينة", nameEn: "Constantine", latitude: 36.3650, longitude: 6.6147, timezone: "Africa/Algiers"),
    ],
  ),
  Country(
    nameAr: "ليبيا",
    nameEn: "Libya",
    cities: [
      City(nameAr: "طرابلس", nameEn: "Tripoli", latitude: 32.8872, longitude: 13.1913, timezone: "Africa/Tripoli"),
      City(nameAr: "بنغازي", nameEn: "Benghazi", latitude: 32.1167, longitude: 20.0667, timezone: "Africa/Tripoli"),
      City(nameAr: "مصراتة", nameEn: "Misrata", latitude: 32.3754, longitude: 15.0925, timezone: "Africa/Tripoli"),
    ],
  ),
  Country(
    nameAr: "السودان",
    nameEn: "Sudan",
    cities: [
      City(nameAr: "الخرطوم", nameEn: "Khartoum", latitude: 15.5007, longitude: 32.5599, timezone: "Africa/Khartoum"),
      City(nameAr: "أم درمان", nameEn: "Omdurman", latitude: 15.6500, longitude: 32.4800, timezone: "Africa/Khartoum"),
      City(nameAr: "بورتسودان", nameEn: "Port Sudan", latitude: 19.6175, longitude: 37.2164, timezone: "Africa/Khartoum"),
    ],
  ),
  Country(
    nameAr: "عواصم ومدن عالمية",
    nameEn: "Global Cities",
    cities: [
      City(nameAr: "لندن", nameEn: "London", latitude: 51.5074, longitude: -0.1278, timezone: "Europe/London"),
      City(nameAr: "باريس", nameEn: "Paris", latitude: 48.8566, longitude: 2.3522, timezone: "Europe/Paris"),
      City(nameAr: "نيويورك", nameEn: "New York", latitude: 40.7128, longitude: -74.0060, timezone: "America/New_York"),
      City(nameAr: "إسطنبول", nameEn: "Istanbul", latitude: 41.0082, longitude: 28.9784, timezone: "Europe/Istanbul"),
    ],
  ),
];
