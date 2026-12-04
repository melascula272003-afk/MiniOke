import 'package:freezed_annotation/freezed_annotation.dart';
import 'json_converters.dart';

part 'rank.freezed.dart';
part 'rank.g.dart';

@freezed
sealed class RankTier with _$RankTier {
  const factory RankTier.croak() = _Croak;
  const factory RankTier.hum() = _Hum;
  const factory RankTier.chord() = _Chord;
  const factory RankTier.melody() = _Melody;
  const factory RankTier.crescendo() = _Crescendo;
  const factory RankTier.forte() = _Forte;
  const factory RankTier.virtuoso() = _Virtuoso;
  const factory RankTier.maestro() = _Maestro;
  const factory RankTier.encore() = _Encore;
}

extension RankTierExt on RankTier {
  int get order => when(
    croak: () => 0,
    hum: () => 1,
    chord: () => 2,
    melody: () => 3,
    crescendo: () => 4,
    forte: () => 5,
    virtuoso: () => 6,
    maestro: () => 7,
    encore: () => 8,
  );

  static const List<RankTier> values = [
    RankTier.croak(),
    RankTier.hum(),
    RankTier.chord(),
    RankTier.melody(),
    RankTier.crescendo(),
    RankTier.forte(),
    RankTier.virtuoso(),
    RankTier.maestro(),
    RankTier.encore(),
  ];

  static RankTier fromString(String value) {
    return switch (value.toLowerCase()) {
      'croak' => RankTier.croak(),
      'hum' => RankTier.hum(),
      'chord' => RankTier.chord(),
      'melody' => RankTier.melody(),
      'crescendo' => RankTier.crescendo(),
      'forte' => RankTier.forte(),
      'virtuoso' => RankTier.virtuoso(),
      'maestro' => RankTier.maestro(),
      'encore' => RankTier.encore(),
      _ => RankTier.croak(),
    };
  }

  String get name => when(
    croak: () => 'Croak',
    hum: () => 'Hum',
    chord: () => 'Chord',
    melody: () => 'Melody',
    crescendo: () => 'Crescendo',
    forte: () => 'Forte',
    virtuoso: () => 'Virtuoso',
    maestro: () => 'Maestro',
    encore: () => 'Encore',
  );

  String get shortName => when(
    croak: () => 'CRK',
    hum: () => 'HUM',
    chord: () => 'CHD',
    melody: () => 'MLD',
    crescendo: () => 'CRS',
    forte: () => 'FRT',
    virtuoso: () => 'VRT',
    maestro: () => 'MST',
    encore: () => 'ENC',
  );

  String get tagline => when(
    croak: () => 'Finding your voice',
    hum: () => 'Steady vibration',
    chord: () => 'Harmony unlocked',
    melody: () => 'Tune master',
    crescendo: () => 'Rising star',
    forte: () => 'Power vocalist',
    virtuoso: () => 'Technical brilliance',
    maestro: () => 'Commanding presence',
    encore: () => 'Legendary status',
  );

  int get mmrFloor => when(
    croak: () => 0,
    hum: () => 800,
    chord: () => 1600,
    melody: () => 2400,
    crescendo: () => 3200,
    forte: () => 4000,
    virtuoso: () => 4800,
    maestro: () => 5600,
    encore: () => 6400,
  );

  int get mmrCeiling => when(
    croak: () => 799,
    hum: () => 1599,
    chord: () => 2399,
    melody: () => 3199,
    crescendo: () => 3999,
    forte: () => 4799,
    virtuoso: () => 5599,
    maestro: () => 6399,
    encore: () => 10000,
  );

  bool get hasDivisions => when(
    croak: () => true,
    hum: () => true,
    chord: () => true,
    melody: () => true,
    crescendo: () => true,
    forte: () => true,
    virtuoso: () => true,
    maestro: () => true,
    encore: () => false,
  );

  RankTier? get nextTier => when(
    croak: () => RankTier.hum(),
    hum: () => RankTier.chord(),
    chord: () => RankTier.melody(),
    melody: () => RankTier.crescendo(),
    crescendo: () => RankTier.forte(),
    forte: () => RankTier.virtuoso(),
    virtuoso: () => RankTier.maestro(),
    maestro: () => RankTier.encore(),
    encore: () => null,
  );

  RankTier? get previousTier => when(
    croak: () => null,
    hum: () => RankTier.croak(),
    chord: () => RankTier.hum(),
    melody: () => RankTier.chord(),
    crescendo: () => RankTier.melody(),
    forte: () => RankTier.crescendo(),
    virtuoso: () => RankTier.forte(),
    maestro: () => RankTier.virtuoso(),
    encore: () => RankTier.maestro(),
  );

  static RankTier fromMmr(int mmr) {
    if (mmr >= 6400) return RankTier.encore();
    if (mmr >= 5600) return RankTier.maestro();
    if (mmr >= 4800) return RankTier.virtuoso();
    if (mmr >= 4000) return RankTier.forte();
    if (mmr >= 3200) return RankTier.crescendo();
    if (mmr >= 2400) return RankTier.melody();
    if (mmr >= 1600) return RankTier.chord();
    if (mmr >= 800) return RankTier.hum();
    return RankTier.croak();
  }

  static int divisionFromMmr(int mmr) {
    final tier = fromMmr(mmr);
    if (!tier.hasDivisions) return 1;
    final tierMmr = mmr - tier.mmrFloor;
    final divisionSize = 800 ~/ 3; // ~266 per division
    if (tierMmr < divisionSize) return 1;
    if (tierMmr < divisionSize * 2) return 2;
    return 3;
  }
}

@freezed
sealed class Rank with _$Rank {
  const factory Rank({
    required String userId,
    @RankTierConverter() required RankTier tier,
    @Default(3) int division,
    @Default(1000) int mmr,
    @Default(1000) int peakMmr,
    @NullableRankTierConverter() @Default(RankTier.croak()) RankTier peakTier,
    required String seasonId,
    @Default(5) int placementRemaining,
    @Default(0) int wins,
    @Default(0) int losses,
    @Default(0) int streak,
    DateTime? lastMatchAt,
    required DateTime updatedAt,
  }) = _Rank;

  factory Rank.fromJson(Map<String, dynamic> json) => _$RankFromJson(json);
}

extension RankExt on Rank {
  double get progressInDivision {
    if (!tier.hasDivisions) return 1.0;
    final tierMmr = mmr - tier.mmrFloor;
    final divisionSize = 800 / 3;
    final divisionStart = (division - 1) * divisionSize;
    return (tierMmr - divisionStart) / divisionSize;
  }

  double get progressToNextTier {
    if (!tier.hasDivisions) return 1.0;
    final mmrInTier = mmr - tier.mmrFloor;
    return mmrInTier / 800;
  }

  int get mmrToNextDivision {
    if (!tier.hasDivisions) return 0;
    final tierMmr = mmr - tier.mmrFloor;
    final divisionSize = 800 / 3;
    final nextDivisionStart = division * divisionSize;
    return (nextDivisionStart - tierMmr).ceil();
  }

  int get mmrToNextTier {
    if (!tier.hasDivisions) return 0;
    return tier.mmrCeiling - mmr + 1;
  }

  String get divisionLabel =>
      tier.hasDivisions ? 'Division ${4 - division}' : 'Top 500';
  String get fullLabel =>
      '${tier.name} ${tier.hasDivisions ? "Division $division" : ""}';
  String get shortLabel =>
      '${tier.shortName} ${tier.hasDivisions ? division : ""}';

  bool get isPlacement => placementRemaining > 0;
  bool get canDecay => tier.order >= RankTier.forte().order;
}

@freezed
sealed class Season with _$Season {
  const factory Season({
    required String id,
    required String name,
    required int number,
    required DateTime startsAt,
    required DateTime endsAt,
    required bool isActive,
    required Map<String, dynamic> rewards,
    required DateTime createdAt,
  }) = _Season;

  factory Season.fromJson(Map<String, dynamic> json) => _$SeasonFromJson(json);
}

extension SeasonExt on Season {
  bool get isCurrent =>
      isActive &&
      DateTime.now().isAfter(startsAt) &&
      DateTime.now().isBefore(endsAt);
  bool get isUpcoming => DateTime.now().isBefore(startsAt);
  bool get isEnded => DateTime.now().isAfter(endsAt);
  Duration get timeRemaining => endsAt.difference(DateTime.now());
  String get timeRemainingLabel {
    final d = timeRemaining.inDays;
    final h = timeRemaining.inHours % 24;
    if (d > 0) return '$d days ${h}h left';
    return '${timeRemaining.inHours}h left';
  }
}
