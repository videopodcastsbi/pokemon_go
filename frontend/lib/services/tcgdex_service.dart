import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service to interact with TCGdex public API
class TcgdexService {
  static const String _baseUrl = 'https://api.tcgdex.net/v2/en';

  /// Fetch all available sets
  Future<List<TcgSet>> getSets() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/sets'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => TcgSet.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Fetch cards from a specific set
  Future<TcgSetDetail?> getSetDetail(String setId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/sets/$setId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return TcgSetDetail.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Fetch single card detail
  Future<TcgCardDetail?> getCardDetail(String cardId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/cards/$cardId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return TcgCardDetail.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

// ═══════════════════════════════════
// MODELS
// ═══════════════════════════════════

/// Set summary from list endpoint
class TcgSet {
  final String id;
  final String name;
  final String? logo;
  final String? symbol;
  final int totalCards;
  final int officialCards;

  TcgSet({
    required this.id,
    required this.name,
    this.logo,
    this.symbol,
    required this.totalCards,
    required this.officialCards,
  });

  factory TcgSet.fromJson(Map<String, dynamic> json) {
    final cardCount = json['cardCount'] as Map<String, dynamic>? ?? {};
    return TcgSet(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      logo: json['logo'],
      symbol: json['symbol'],
      totalCards: cardCount['total'] ?? 0,
      officialCards: cardCount['official'] ?? 0,
    );
  }
}

/// Set detail with cards list
class TcgSetDetail {
  final String id;
  final String name;
  final String? logo;
  final List<TcgCardSummary> cards;

  TcgSetDetail({
    required this.id,
    required this.name,
    this.logo,
    required this.cards,
  });

  factory TcgSetDetail.fromJson(Map<String, dynamic> json) {
    final cardsJson = json['cards'] as List<dynamic>? ?? [];
    return TcgSetDetail(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      logo: json['logo'],
      cards: cardsJson.map((c) => TcgCardSummary.fromJson(c)).toList(),
    );
  }
}

/// Card summary from set detail
class TcgCardSummary {
  final String id;
  final String localId;
  final String name;
  final String? image;

  TcgCardSummary({
    required this.id,
    required this.localId,
    required this.name,
    this.image,
  });

  factory TcgCardSummary.fromJson(Map<String, dynamic> json) {
    return TcgCardSummary(
      id: json['id'] ?? '',
      localId: json['localId'] ?? '',
      name: json['name'] ?? '',
      image: json['image'],
    );
  }

  /// Get high-res image URL (append /high.webp)
  String get imageHigh => image != null ? '$image/high.webp' : '';

  /// Get low-res image URL (append /low.webp)
  String get imageLow => image != null ? '$image/low.webp' : '';
}

/// Full card detail
class TcgCardDetail {
  final String id;
  final String name;
  final String? image;
  final String? category;
  final String? illustrator;
  final String? rarity;
  final int? hp;
  final List<String> types;
  final String? stage;
  final String? evolveFrom;
  final List<TcgAttack> attacks;
  final List<TcgWeakness> weaknesses;
  final List<TcgResistance> resistances;
  final int? retreat;
  final TcgSetInfo? set;

  TcgCardDetail({
    required this.id,
    required this.name,
    this.image,
    this.category,
    this.illustrator,
    this.rarity,
    this.hp,
    this.types = const [],
    this.stage,
    this.evolveFrom,
    this.attacks = const [],
    this.weaknesses = const [],
    this.resistances = const [],
    this.retreat,
    this.set,
  });

  factory TcgCardDetail.fromJson(Map<String, dynamic> json) {
    return TcgCardDetail(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      image: json['image'],
      category: json['category'],
      illustrator: json['illustrator'],
      rarity: json['rarity'],
      hp: json['hp'],
      types:
          (json['types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      stage: json['stage'],
      evolveFrom: json['evolveFrom'],
      attacks:
          (json['attacks'] as List<dynamic>?)
              ?.map((a) => TcgAttack.fromJson(a))
              .toList() ??
          [],
      weaknesses:
          (json['weaknesses'] as List<dynamic>?)
              ?.map((w) => TcgWeakness.fromJson(w))
              .toList() ??
          [],
      resistances:
          (json['resistances'] as List<dynamic>?)
              ?.map((r) => TcgResistance.fromJson(r))
              .toList() ??
          [],
      retreat: json['retreat'],
      set: json['set'] != null ? TcgSetInfo.fromJson(json['set']) : null,
    );
  }

  String get imageHigh => image != null ? '$image/high.webp' : '';
  String get imageLow => image != null ? '$image/low.webp' : '';
}

class TcgAttack {
  final String name;
  final String? effect;
  final dynamic damage;
  final List<String> cost;

  TcgAttack({
    required this.name,
    this.effect,
    this.damage,
    this.cost = const [],
  });

  factory TcgAttack.fromJson(Map<String, dynamic> json) {
    return TcgAttack(
      name: json['name'] ?? '',
      effect: json['effect'],
      damage: json['damage'],
      cost:
          (json['cost'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
    );
  }
}

class TcgWeakness {
  final String type;
  final String value;

  TcgWeakness({required this.type, required this.value});

  factory TcgWeakness.fromJson(Map<String, dynamic> json) {
    return TcgWeakness(type: json['type'] ?? '', value: json['value'] ?? '');
  }
}

class TcgResistance {
  final String type;
  final String value;

  TcgResistance({required this.type, required this.value});

  factory TcgResistance.fromJson(Map<String, dynamic> json) {
    return TcgResistance(type: json['type'] ?? '', value: json['value'] ?? '');
  }
}

class TcgSetInfo {
  final String id;
  final String name;
  final String? logo;

  TcgSetInfo({required this.id, required this.name, this.logo});

  factory TcgSetInfo.fromJson(Map<String, dynamic> json) {
    return TcgSetInfo(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      logo: json['logo'],
    );
  }
}
