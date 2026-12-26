import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Ev modeli - Kullanıcıların bağlı olduğu takımlar
class House {
  final String id;
  final String name;
  final String? description;
  final String colorHex;
  final String iconName;
  final int totalPoints;
  final int bonusPoints; // Admin tarafından eklenen/çıkarılan puanlar
  final DateTime createdAt;
  final int memberCount;

  const House({
    required this.id,
    required this.name,
    this.description,
    required this.colorHex,
    this.iconName = 'home',
    this.totalPoints = 0,
    this.bonusPoints = 0,
    required this.createdAt,
    this.memberCount = 0,
  });

  /// Toplam puan hesaplama (okuma + bonus)
  int get displayPoints => totalPoints + bonusPoints;

  /// Kişi başı puan (sıralama için; memberCount 0 ise 0)
  double get pointsPerPerson =>
      memberCount > 0 ? (displayPoints / memberCount) : 0.0;

  /// Kişi başı puan metni (gösterim için; tam sayı ise "12", değilse "12.5")
  String get pointsPerPersonLabel =>
      pointsPerPerson == pointsPerPerson.roundToDouble()
          ? '${pointsPerPerson.toInt()}'
          : pointsPerPerson.toStringAsFixed(1);

  /// Renk objesi
  Color get color => Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

  /// İkon objesi
  IconData get icon {
    switch (iconName) {
      case 'mosque':
        return Icons.mosque;
      case 'star':
        return Icons.star;
      case 'crescent':
        return Icons.nightlight_round;
      case 'book':
        return Icons.menu_book;
      case 'lamp':
        return Icons.lightbulb;
      case 'moon':
        return Icons.brightness_3;
      case 'diamond':
        return Icons.diamond;
      case 'crown':
        return Icons.workspace_premium;
      default:
        return Icons.home;
    }
  }

  /// Firestore'dan okuma
  factory House.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return House(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'],
      colorHex: data['colorHex'] ?? '#1B5E20',
      iconName: data['iconName'] ?? 'home',
      totalPoints: data['totalPoints'] ?? 0,
      bonusPoints: data['bonusPoints'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      memberCount: data['memberCount'] ?? 0,
    );
  }

  /// Firestore'a yazma
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'colorHex': colorHex,
      'iconName': iconName,
      'totalPoints': totalPoints,
      'bonusPoints': bonusPoints,
      'createdAt': Timestamp.fromDate(createdAt),
      'memberCount': memberCount,
    };
  }

  /// Kopyalama metodu
  House copyWith({
    String? id,
    String? name,
    String? description,
    String? colorHex,
    String? iconName,
    int? totalPoints,
    int? bonusPoints,
    DateTime? createdAt,
    int? memberCount,
  }) {
    return House(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      totalPoints: totalPoints ?? this.totalPoints,
      bonusPoints: bonusPoints ?? this.bonusPoints,
      createdAt: createdAt ?? this.createdAt,
      memberCount: memberCount ?? this.memberCount,
    );
  }

  @override
  String toString() {
    return 'House(id: $id, name: $name, displayPoints: $displayPoints, memberCount: $memberCount)';
  }
}

/// Kullanılabilir ev ikonları
class HouseIcons {
  static List<Map<String, dynamic>> get available => [
    {'name': 'home', 'icon': Icons.home, 'label': 'Ev'},
    {'name': 'mosque', 'icon': Icons.mosque, 'label': 'Cami'},
    {'name': 'star', 'icon': Icons.star, 'label': 'Yıldız'},
    {'name': 'crescent', 'icon': Icons.nightlight_round, 'label': 'Hilal'},
    {'name': 'book', 'icon': Icons.menu_book, 'label': 'Kitap'},
    {'name': 'lamp', 'icon': Icons.lightbulb, 'label': 'Lamba'},
    {'name': 'moon', 'icon': Icons.brightness_3, 'label': 'Ay'},
    {'name': 'diamond', 'icon': Icons.diamond, 'label': 'Elmas'},
    {'name': 'crown', 'icon': Icons.workspace_premium, 'label': 'Taç'},
  ];
}

/// Kullanılabilir ev renkleri
class HouseColors {
  static const List<Map<String, dynamic>> available = [
    {'hex': '#1B5E20', 'name': 'Koyu Yeşil'},
    {'hex': '#2E7D32', 'name': 'Yeşil'},
    {'hex': '#0288D1', 'name': 'Mavi'},
    {'hex': '#7B1FA2', 'name': 'Mor'},
    {'hex': '#C62828', 'name': 'Kırmızı'},
    {'hex': '#EF6C00', 'name': 'Turuncu'},
    {'hex': '#00838F', 'name': 'Turkuaz'},
    {'hex': '#4527A0', 'name': 'İndigo'},
    {'hex': '#D4AF37', 'name': 'Altın'},
  ];
}
