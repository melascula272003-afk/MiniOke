import '../models/song.dart';

const sampleSongs = <Song>[
  Song(
    id: 'song-001',
    title: 'Bituin',
    artist: 'Clara Sol',
    genre: 'OPM',
    language: 'Filipino',
    durationSeconds: 218,
    coverColor: 0xFF573F9E,
    isFeatured: true,
    bpm: 92,
    difficulty: SongDifficulty.normal(),
  ),
  Song(
    id: 'song-002',
    title: 'Paper Skies',
    artist: 'June Harbor',
    genre: 'Pop',
    language: 'English',
    durationSeconds: 194,
    coverColor: 0xFF367D82,
    isFeatured: false,
    bpm: 120,
    difficulty: SongDifficulty.easy(),
  ),
  Song(
    id: 'song-003',
    title: 'Dahan-Dahan',
    artist: 'Mila Reyes',
    genre: 'OPM',
    language: 'Filipino',
    durationSeconds: 231,
    coverColor: 0xFFAE654C,
    isFeatured: false,
    bpm: 88,
    difficulty: SongDifficulty.normal(),
  ),
  Song(
    id: 'song-004',
    title: 'Midnight Radio',
    artist: 'The Satellites',
    genre: 'R&B',
    language: 'English',
    durationSeconds: 207,
    coverColor: 0xFF4F658D,
    isFeatured: false,
    bpm: 96,
    difficulty: SongDifficulty.normal(),
  ),
  Song(
    id: 'song-005',
    title: 'Golden Hourglass',
    artist: 'Luna Vale',
    genre: 'Indie',
    language: 'English',
    durationSeconds: 202,
    coverColor: 0xFFB07945,
    isFeatured: false,
    bpm: 104,
    difficulty: SongDifficulty.hard(),
  ),
  Song(
    id: 'song-006',
    title: 'Tahanan',
    artist: 'Amihan',
    genre: 'OPM',
    language: 'Filipino',
    durationSeconds: 245,
    coverColor: 0xFF39715F,
    isFeatured: false,
    bpm: 84,
    difficulty: SongDifficulty.easy(),
  ),
];

/// Built-in original practice lyrics keyed by song ID (0-cost offline karaoke).
const Map<String, List<String>> sampleSongLyrics = {
  'song-001': [
    'Sa ilalim ng tahimik na gabi',
    'Mga bituin ay kumikislap muli',
    'Sabayan ang himig ng ating puso',
    'Awitin nang buo, huwag kang susuko',
    'Liwanag sa dilim ay laging narito',
    'Ikaw ang bituin sa gabing ito',
  ],
  'song-002': [
    'Folding little wishes out of paper skies',
    'Chasing every melody before it flies',
    'Lift your voice up higher, let the chorus ring',
    'Every quiet heartbeat has a song to sing',
    'Dancing through the sunlight, clear and bright',
    'Holding onto rhythm all through the night',
  ],
  'song-003': [
    'Dahan-dahan lang sa paghakbang',
    'Damhin ang bawat tono na dumaraan',
    'Huminga nang malalim, sabay sa tugtog',
    'Ang boses mo ang nagbibigay-sigla',
    'Kahit saan mapadpad ang himig',
    'Dahan-dahan, tayo ay aawit',
  ],
  'song-004': [
    'Static humming softly on the midnight dial',
    'Playing all our favorite tunes for miles and miles',
    'Smooth and steady groove beneath the neon glow',
    'Sing it from the soul and let the feeling flow',
    'Late night frequencies calling out your name',
    'Midnight radio, never sounds the same',
  ],
  'song-005': [
    'Sand slips slowly through the golden hourglass',
    'Echoes of the melodies that never pass',
    'Turn the tempo up and reach the highest note',
    'Every single lyric that we ever wrote',
    'Shining in the amber light of yesterday',
    'Sing until the shadows fade away',
  ],
  'song-006': [
    'Sa bawat pag-uwi, may awit na naghihintay',
    'Init ng tahanan, payapa at tunay',
    'Sabay-sabay nating ibigay ang himig',
    'Puno ng pag-asa ang bawat pag-ibig',
    'Kahit malayo man ang lakbayin',
    'Sa tahanan ng musika, tayo ay babalik',
  ],
};

/// Timestamped `.lrc` lyrics for synchronized karaoke highlighting.
const Map<String, String> sampleSongLrcLyrics = {
  'song-001': '''
[00:00.00]Sa ilalim ng tahimik na gabi
[00:05.50]Mga bituin ay kumikislap muli
[00:11.00]Sabayan ang himig ng ating puso
[00:16.50]Awitin nang buo, huwag kang susuko
[00:22.00]Liwanag sa dilim ay laging narito
[00:27.50]Ikaw ang bituin sa gabing ito
''',
  'song-002': '''
[00:00.00]Folding little wishes out of paper skies
[00:05.00]Chasing every melody before it flies
[00:10.00]Lift your voice up higher, let the chorus ring
[00:15.00]Every quiet heartbeat has a song to sing
[00:20.00]Dancing through the sunlight, clear and bright
[00:25.00]Holding onto rhythm all through the night
''',
};
