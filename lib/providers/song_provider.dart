import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/song.dart';
import '../services/supabase_service.dart';

final songsProvider = FutureProvider.family<List<Song>, SongFilter>((
  ref,
  filter,
) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getSongs(
    genre: filter.genre,
    language: filter.language,
    difficulty: filter.difficulty,
    featured: filter.featured,
    search: filter.search,
    limit: filter.limit,
    offset: filter.offset,
  );
});

final featuredSongsProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getSongs(featured: true, limit: 10);
});

final songDetailProvider = FutureProvider.family<Song?, String>((
  ref,
  songId,
) async {
  final service = ref.read(supabaseServiceProvider);
  return await service.getSong(songId);
});

const _unset = Object();

class SongFilter {
  final String? genre;
  final String? language;
  final String? difficulty;
  final bool? featured;
  final String? search;
  final int limit;
  final int offset;

  const SongFilter({
    this.genre,
    this.language,
    this.difficulty,
    this.featured,
    this.search,
    this.limit = 50,
    this.offset = 0,
  });

  SongFilter copyWith({
    Object? genre = _unset,
    Object? language = _unset,
    Object? difficulty = _unset,
    Object? featured = _unset,
    Object? search = _unset,
    int? limit,
    int? offset,
  }) {
    return SongFilter(
      genre: identical(genre, _unset) ? this.genre : genre as String?,
      language: identical(language, _unset)
          ? this.language
          : language as String?,
      difficulty: identical(difficulty, _unset)
          ? this.difficulty
          : difficulty as String?,
      featured: identical(featured, _unset) ? this.featured : featured as bool?,
      search: identical(search, _unset) ? this.search : search as String?,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SongFilter &&
          runtimeType == other.runtimeType &&
          genre == other.genre &&
          language == other.language &&
          difficulty == other.difficulty &&
          featured == other.featured &&
          search == other.search &&
          limit == other.limit &&
          offset == other.offset;

  @override
  int get hashCode =>
      Object.hash(genre, language, difficulty, featured, search, limit, offset);
}

class SongSearchNotifier extends Notifier<SongFilter> {
  @override
  SongFilter build() => const SongFilter();

  void setSearch(String query) {
    state = state.copyWith(search: query.isEmpty ? null : query, offset: 0);
  }

  void setGenre(String? genre) {
    state = state.copyWith(genre: genre, offset: 0);
  }

  void setLanguage(String? language) {
    state = state.copyWith(language: language, offset: 0);
  }

  void setDifficulty(String? difficulty) {
    state = state.copyWith(difficulty: difficulty, offset: 0);
  }

  void setFeatured(bool? featured) {
    state = state.copyWith(featured: featured, offset: 0);
  }

  void nextPage() {
    state = state.copyWith(offset: state.offset + state.limit);
  }

  void reset() {
    state = const SongFilter();
  }
}

final songSearchNotifierProvider =
    NotifierProvider<SongSearchNotifier, SongFilter>(SongSearchNotifier.new);
