// Not translated.
const randomQuotes = [
  'I like me better when I\'m with you.', // Lauv
  'The best disinfectant is a smile.',
  'You\'re lovely.',
  'The cake is a lie.', // Portal 1|2
  'For the universe said I love you, because you are love.', // - Minecraft poem
  'https://www.youtube.com/watch?v=dQw4w9WgXcQ', // - Rick Astley
  'If failure is for breakfast, then what\'s for dinner?',
  'Be-better in stereo!', // Liv & Maddie
  '100 x 35!',
  // depends on how I felt the day I woke up
  "Las vacas NO son majestuosas",
  "Las vacas son majestuosas",
  'Tux cats are so handsome.',
  'Quizas no fue coincidencia encontrarme contigo.', // Colgando en tus manos - Carlos Baute & Marta Sánchez
  'I am Groot.', // Guardians of the Galaxy
  'Sunlight is said to be the best of disinfectants - US Supreme Court Justice Louis Brandeis', // - US Supreme Court Justice Louis Brandeis
  'I am inevitable.', // Avengers: Endgame
  'I am Iron Man.', // Avengers: Endgame
  'La gente buena no se entierran, se siembra - Pedro Capo', // La Fiesta - Pedro Capo
  'Pasito pasito, suave suavecito', // Despacito - Luis Fonsi
  'Where in the world is Tarzan?', // Carmen Sandiego
  'Silly goose.',
  'Just you & I defying gravity', // Wicked
  'Yo solo quiero, un poco de cafe', // Quiero Cafe - Jovani Vazquez
  'One day you\'ll leave this world behind, so live a life you will remember - Avicii', // RIP AVICII
  'Yo te miro y todo me da vueltas - Presiento | Morat', // Presiento - Morat
  'El mundo esta compuesto de atomos y lecciones de vida - Aramis', // Prof. Rafael Aramis Lopez Vargas
  'Resuelve!', // JP
  'I\'m gonna reach for the stars, although they look pretty far - Tomoya Ohtani', // Sonic Colors Theme Song
  'Say Geronimo!', // Geronimo - Sheppard
  'I\'m making a note here. Huge success. It\'s hard to overstate my satisfaction.', // Portal 2
  'We do what we must because we can.', // Portal 2
  'Loki with a cookie.',
  'Rainbows are cool!',
  'The quick brown fox jumps over the lazy dog.',
  'My rainbow beautiful special cow without scoliosis.',
  'You\'ve got a friend in me.', // Toy Story
  'You never know. You hope for the best and make do with what you get.', // Nick Fury,
  'Vamos pa\' la playa, pa\' curarte el alma; Cierra la pantalla, abre la Medalla', // - Calma - Pedro Capo
];

/// Share of [randomQuotes] that [shuffledQuotes] cycles through.
const _sampleFraction = 0.1;

/// A sample of [randomQuotes] in an order that holds all day and changes
/// daily. Uses the Solid app's shuffle.
List<String> shuffledQuotes([DateTime? now]) {
  final date = now ?? DateTime.now();
  final dayOfYear = date.difference(DateTime(date.year, 1, 0)).inDays;
  final rng = _Mulberry32(dayOfYear);
  final quotes = [...randomQuotes];

  for (var i = quotes.length - 1; i > 0; i--) {
    final j = (rng.next() * (i + 1)).floor();
    final swap = quotes[i];
    quotes[i] = quotes[j];
    quotes[j] = swap;
  }

  final size = (quotes.length * _sampleFraction).round().clamp(
    1,
    quotes.length,
  );
  return quotes.sublist(0, size);
}

/// Seeded PRNG, with JavaScript's 32-bit integer math.
class _Mulberry32 {
  _Mulberry32(this._seed);

  int _seed;

  static int _imul(int a, int b) => (a * b).toSigned(32);
  static int _ushr(int a, int n) => a.toUnsigned(32) >> n;

  double next() {
    _seed = (_seed + 0x6d2b79f5).toSigned(32);
    var t = _imul(_seed ^ _ushr(_seed, 15), 1 | _seed);
    t = (t + _imul(t ^ _ushr(t, 7), 61 | t)).toSigned(32) ^ t;
    return (t ^ _ushr(t, 14)).toUnsigned(32) / 4294967296;
  }
}
