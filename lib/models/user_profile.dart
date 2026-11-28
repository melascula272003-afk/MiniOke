import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

@freezed
sealed class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String username,
    String? displayName,
    String? avatarUrl,
    required String region,
    String? bio,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

@freezed
sealed class Region with _$Region {
  const factory Region.ph() = _PH;
  const factory Region.us() = _US;
  const factory Region.sg() = _SG;
  const factory Region.jp() = _JP;
  const factory Region.kr() = _KR;
  const factory Region.eu() = _EU;
  const factory Region.other() = _Other;

  const Region._();

  static Region fromString(String value) {
    return switch (value) {
      'PH' => const Region.ph(),
      'US' => const Region.us(),
      'SG' => const Region.sg(),
      'JP' => const Region.jp(),
      'KR' => const Region.kr(),
      'EU' => const Region.eu(),
      _ => const Region.other(),
    };
  }

  String get code => when(
    ph: () => 'PH',
    us: () => 'US',
    sg: () => 'SG',
    jp: () => 'JP',
    kr: () => 'KR',
    eu: () => 'EU',
    other: () => 'OTHER',
  );

  String get displayName => when(
    ph: () => 'Philippines',
    us: () => 'United States',
    sg: () => 'Singapore',
    jp: () => 'Japan',
    kr: () => 'Korea',
    eu: () => 'Europe',
    other: () => 'Other',
  );
}

extension UserProfileExt on UserProfile {
  String get effectiveDisplayName => displayName ?? username;
  String get initials => effectiveDisplayName
      .split(' ')
      .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
      .take(2)
      .join();
}
