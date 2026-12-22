// The Extreme levels: 100 hand-picked puzzles played in order, each one
// harder than the last. Levels 1-50 are Extreme; 51-100 are Mythic, which add
// new rules on top. Kept free of Flutter so the rules are easy to test.

/// The ten tiers of levels, ten levels each. Every tier tightens the rules of
/// the one before it.
enum ExtremeTier {
  // Extreme, levels 1-50
  gilded(
    name: 'Gilded',
    tagline: 'Rare letters and vowel-starved words',
    maxAttempts: 5,
    hints: 1,
  ),
  onyx(name: 'Onyx', tagline: 'Doubled letters and odd shapes', maxAttempts: 5),
  obsidian(
    name: 'Obsidian',
    tagline: 'Six letters, few vowels, strange pairs',
    maxAttempts: 5,
  ),
  phantom(
    name: 'Phantom',
    tagline: 'Word traps with up to 17 look-alikes',
    maxAttempts: 5,
    blind: true,
  ),
  sovereign(
    name: 'Sovereign',
    tagline: 'Four guesses. No mercy.',
    maxAttempts: 4,
    blind: true,
  ),

  // Mythic, levels 51-100
  eclipse(
    name: 'Eclipse',
    tagline: 'No colours. Each row only tells you how many letters are right',
    maxAttempts: 6,
    blind: true,
    countsOnly: true,
  ),
  inferno(
    name: 'Inferno',
    tagline: 'Big six-letter words against a 90-second clock',
    maxAttempts: 4,
    blind: true,
    seconds: 90,
  ),
  voidTier(
    name: 'Void',
    tagline: 'E and A are sealed. Find words without them',
    maxAttempts: 4,
    blind: true,
    sealed: 'ea',
  ),
  celestial(
    name: 'Celestial',
    tagline: 'Counts only, six letters, three minutes',
    maxAttempts: 6,
    blind: true,
    countsOnly: true,
    seconds: 180,
  ),
  infinity(
    name: 'Infinity',
    tagline: 'Every rule at once. The last ten levels',
    maxAttempts: 6,
    blind: true,
    countsOnly: true,
    seconds: 150,
    sealed: 'eas',
  );

  final String name;
  final String tagline;
  final int maxAttempts;
  final int hints;
  final bool blind;
  final bool countsOnly;

  /// Time limit for the whole level, or 0 for none.
  final int seconds;

  /// Letters that cannot be typed on this tier.
  final String sealed;

  const ExtremeTier({
    required this.name,
    required this.tagline,
    required this.maxAttempts,
    this.hints = 0,
    this.blind = false,
    this.countsOnly = false,
    this.seconds = 0,
    this.sealed = '',
  });

  int get firstLevel => index * 10 + 1;
  int get lastLevel => index * 10 + 10;

  /// Mythic tiers are levels 51-100.
  bool get isMythic => index >= ExtremeTier.eclipse.index;

  /// Hard mode is on everywhere except count-only tiers, where it would give
  /// away which letters are right.
  bool get hardMode => !countsOnly;

  /// The rules in one line, e.g. "4 guesses · Hard mode · Blind keyboard".
  String get rules => [
    '$maxAttempts guesses',
    if (hardMode) 'Hard mode',
    if (countsOnly) 'Counts only',
    if (seconds > 0)
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} clock',
    if (sealed.isNotEmpty) '${sealed.toUpperCase().split('').join(' ')} sealed',
    if (hints > 0) '$hints hint' else if (!blind) 'No hints',
    if (blind && !countsOnly) 'Blind keyboard',
  ].join(' · ');
}

/// One level. The rules come from its tier.
class ExtremeLevel {
  /// 1 to 100.
  final int number;
  final String word;
  final ExtremeTier tier;

  /// Why this word is hard, shown once the level is finished.
  final String twist;

  const ExtremeLevel(this.number, this.word, this.tier, this.twist);

  int get wordLength => word.length;
  int get maxAttempts => tier.maxAttempts;
  int get hints => tier.hints;
  bool get hardMode => tier.hardMode;

  /// The on-screen keyboard stops showing letter colours, so every clue has
  /// to be read from the board.
  bool get blindKeyboard => tier.blind;

  /// Rows show only how many letters are in the right place and how many are
  /// in the word, never which ones.
  bool get countsOnly => tier.countsOnly;

  /// Time limit, or null for none.
  Duration? get timeLimit =>
      tier.seconds > 0 ? Duration(seconds: tier.seconds) : null;

  /// Letters that cannot be typed.
  Set<String> get sealed =>
      tier.sealed.split('').where((c) => c.isNotEmpty).toSet();

  /// Points for a win: more for higher tiers and for spare guesses.
  int pointsFor(int guessesUsed) =>
      15 + tier.index * 5 + (maxAttempts - guessesUsed) * 4;
}

const _g = ExtremeTier.gilded;
const _o = ExtremeTier.onyx;
const _b = ExtremeTier.obsidian;
const _p = ExtremeTier.phantom;
const _s = ExtremeTier.sovereign;
const _e = ExtremeTier.eclipse;
const _i = ExtremeTier.inferno;
const _v = ExtremeTier.voidTier;
const _c = ExtremeTier.celestial;
const _x = ExtremeTier.infinity;

/// All 100 levels in play order.
const List<ExtremeLevel> extremeLevels = [
  // Gilded: rare letters and vowel-starved words
  ExtremeLevel(1, 'vivid', _g, 'Two Vs and the same vowel twice'),
  ExtremeLevel(2, 'nymph', _g, 'No vowel at all, Y does the work'),
  ExtremeLevel(3, 'gawk', _g, 'A rare AW, with hawk waiting as the decoy'),
  ExtremeLevel(4, 'foyer', _g, 'Y sits where you expect a vowel'),
  ExtremeLevel(5, 'tryst', _g, 'One vowel-ish Y and a repeated T'),
  ExtremeLevel(6, 'quaff', _g, 'QU at the front, a double F at the end'),
  ExtremeLevel(7, 'kiosk', _g, 'Two Ks around a rare IO pair'),
  ExtremeLevel(8, 'glyph', _g, 'Y is the only vowel'),
  ExtremeLevel(9, 'pique', _g, 'Ends in the French -IQUE'),
  ExtremeLevel(10, 'jazzy', _g, 'A J, a double Z and a Y'),

  // Onyx: doubled letters and odd shapes
  ExtremeLevel(11, 'fuzzy', _o, 'Double Z behind a single U'),
  ExtremeLevel(12, 'joker', _o, 'One of joked, jokes, jokey, poker and toker'),
  ExtremeLevel(
    13,
    'boxer',
    _o,
    'X in the middle, with borer, bower and boner nearby',
  ),
  ExtremeLevel(14, 'gauze', _o, 'Three vowels and a Z'),
  ExtremeLevel(
    15,
    'mummy',
    _o,
    'Three Ms, with dummy, gummy and tummy waiting',
  ),
  ExtremeLevel(16, 'crypt', _o, 'No vowel, five common consonants'),
  ExtremeLevel(17, 'lymph', _o, 'No vowel, and an MPH cluster'),
  ExtremeLevel(18, 'kayak', _o, 'A palindrome with two Ks'),
  ExtremeLevel(19, 'waltz', _o, 'Ends in a rare LTZ'),
  ExtremeLevel(20, 'whizz', _o, 'One vowel and a double Z'),

  // Obsidian: six letters, few vowels, strange pairs
  ExtremeLevel(21, 'sphinx', _b, 'One vowel and an X at the end'),
  ExtremeLevel(22, 'zephyr', _b, 'Z, PH and Y in one word'),
  ExtremeLevel(23, 'quartz', _b, 'Starts with Q and ends with Z'),
  ExtremeLevel(24, 'jigsaw', _b, 'J and W at both ends'),
  ExtremeLevel(25, 'voodoo', _b, 'Four Os and only two other letters'),
  ExtremeLevel(26, 'bazaar', _b, 'Three As, two of them side by side'),
  ExtremeLevel(27, 'kitsch', _b, 'Five consonants around a single I'),
  ExtremeLevel(28, 'jockey', _b, 'J, CK and EY together'),
  ExtremeLevel(29, 'fizzle', _b, 'A double Z inside a common ending'),
  ExtremeLevel(30, 'rhythm', _b, 'Six letters and no vowel at all'),

  // Phantom: word traps, with the keyboard gone dark
  ExtremeLevel(
    31,
    'hound',
    _p,
    'bound, found, mound, pound, round, sound and wound all fit',
  ),
  ExtremeLevel(32, 'ditty', _p, 'bitty, kitty, nitty and witty all fit'),
  ExtremeLevel(33, 'vaunt', _p, 'gaunt, haunt, jaunt and taunt all fit'),
  ExtremeLevel(34, 'riper', _p, 'ricer, rider, rimer, riser and river all fit'),
  ExtremeLevel(35, 'daddy', _p, 'baddy, caddy, faddy, laddy and paddy all fit'),
  ExtremeLevel(
    36,
    'latch',
    _p,
    'batch, catch, hatch, match, patch and watch all fit',
  ),
  ExtremeLevel(
    37,
    'parer',
    _p,
    'pacer, pager, paler, paper, pater, paver and payer all fit',
  ),
  ExtremeLevel(
    38,
    'mower',
    _p,
    'bower, cower, lower, power, rower, sower and tower all fit',
  ),
  ExtremeLevel(39, 'wager', _p, 'cager, eager, lager, pager and sager all fit'),
  ExtremeLevel(40, 'dill', _p, 'One of 17 words ending in -ILL'),

  // Sovereign: four guesses, blind keyboard
  ExtremeLevel(41, 'jinx', _s, 'J and X in four letters'),
  ExtremeLevel(42, 'quiz', _s, 'Q, U and Z with a single I'),
  ExtremeLevel(
    43,
    'fjord',
    _s,
    'FJ: a pair almost no English word starts with',
  ),
  ExtremeLevel(44, 'pygmy', _s, 'Two Ys and no other vowel'),
  ExtremeLevel(45, 'buxom', _s, 'An X between two lone vowels'),
  ExtremeLevel(46, 'epoxy', _s, 'E, O and Y around a P and an X'),
  ExtremeLevel(47, 'affix', _s, 'Double F and an X'),
  ExtremeLevel(48, 'yacht', _s, 'A silent CH most people misspell'),
  ExtremeLevel(
    49,
    'golly',
    _s,
    'dolly, folly, holly, jolly, lolly and molly all fit',
  ),
  ExtremeLevel(
    50,
    'zigzag',
    _s,
    'The final level: two Zs, two Gs, one I, one A',
  ),
  // Eclipse: count-only rows
  ExtremeLevel(51, 'ghoul', _e, 'GH at the front and a rare OU pair'),
  ExtremeLevel(52, 'plumb', _e, 'A silent B at the end'),
  ExtremeLevel(53, 'dwarf', _e, 'DW is one of the rarest openings'),
  ExtremeLevel(54, 'knelt', _e, 'A silent K and one vowel'),
  ExtremeLevel(55, 'blitz', _e, 'Ends in TZ, with one vowel'),
  ExtremeLevel(56, 'crimp', _e, 'Five letters, one vowel, two clusters'),
  ExtremeLevel(57, 'whelp', _e, 'WH and LP around a lone E'),
  ExtremeLevel(58, 'vixen', _e, 'V and X in five letters'),
  ExtremeLevel(59, 'jumpy', _e, 'J, MP and a Y'),
  ExtremeLevel(60, 'wrung', _e, 'A silent W and an NG ending'),

  // Inferno: six letters against the clock
  ExtremeLevel(61, 'frenzy', _i, 'NZ in the middle and a Y to finish'),
  ExtremeLevel(62, 'cobweb', _i, 'Two Bs and a W, one vowel each side'),
  ExtremeLevel(63, 'wizard', _i, 'W, Z and D with only I and A'),
  ExtremeLevel(64, 'hijack', _i, 'An IJ pair that almost never happens'),
  ExtremeLevel(65, 'jovial', _i, 'J and V with three vowels'),
  ExtremeLevel(66, 'quiver', _i, 'QU and V together'),
  ExtremeLevel(67, 'zodiac', _i, 'Starts with Z, ends with C'),
  ExtremeLevel(68, 'wombat', _i, 'MB in the middle, with W and T at the ends'),
  ExtremeLevel(69, 'sketch', _i, 'Five consonants: SK and TCH'),
  ExtremeLevel(70, 'squash', _i, 'Two Ss, QU and SH'),

  // Void: E and A are sealed
  ExtremeLevel(71, 'frolic', _v, 'Only O and I to work with'),
  ExtremeLevel(72, 'unlock', _v, 'U and O split by NL'),
  ExtremeLevel(73, 'pundit', _v, 'Two vowels, four consonants'),
  ExtremeLevel(74, 'muffin', _v, 'A double F between U and I'),
  ExtremeLevel(75, 'hiccup', _v, 'A double C and no E or A'),
  ExtremeLevel(76, 'puffin', _v, 'Twin of muffin, one letter apart'),
  ExtremeLevel(77, 'uphill', _v, 'PH and a double L'),
  ExtremeLevel(78, 'outwit', _v, 'Two Ts and an OU start'),
  ExtremeLevel(79, 'tomboy', _v, 'Two Os and a Y'),
  ExtremeLevel(80, 'goblin', _v, 'BL in the middle, O and I around it'),

  // Celestial: counts only, six letters, three minutes
  ExtremeLevel(81, 'glitch', _c, 'One vowel and TCH'),
  ExtremeLevel(82, 'walrus', _c, 'LR: a pair you rarely try'),
  ExtremeLevel(83, 'plight', _c, 'A silent GH, one vowel'),
  ExtremeLevel(84, 'cypher', _c, 'Y and PH in place of vowels'),
  ExtremeLevel(85, 'breezy', _c, 'A double E and a Z'),
  ExtremeLevel(86, 'juggle', _c, 'J and a double G'),
  ExtremeLevel(87, 'mayhem', _c, 'Two Ms and a Y in the middle'),
  ExtremeLevel(88, 'oyster', _c, 'Starts with OY'),
  ExtremeLevel(89, 'fathom', _c, 'TH between two lone vowels'),
  ExtremeLevel(90, 'nuance', _c, 'Three vowels, two Ns'),

  // Infinity: counts only, a clock, and E, A and S sealed
  ExtremeLevel(91, 'hybrid', _x, 'Y stands in for a vowel'),
  ExtremeLevel(92, 'python', _x, 'Y and TH, one real vowel'),
  ExtremeLevel(93, 'uncork', _x, 'U and O, with NC and RK'),
  ExtremeLevel(94, 'zircon', _x, 'Z at the front, a rare word'),
  ExtremeLevel(95, 'turnip', _x, 'RN in the middle'),
  ExtremeLevel(96, 'pulpit', _x, 'Two Ps, U and I'),
  ExtremeLevel(97, 'oblong', _x, 'Two Os and an NG ending'),
  ExtremeLevel(98, 'quorum', _x, 'QU, two Us and an M'),
  ExtremeLevel(99, 'victor', _x, 'CT in the middle, O and I'),
  ExtremeLevel(
    100,
    'cuckoo',
    _x,
    'The final level: only C, U, K and O, three of them twice',
  ),
];

/// Every Extreme word, so they are always accepted as guesses.
Iterable<String> extremeWords(int length) =>
    extremeLevels.map((l) => l.word).where((w) => w.length == length);

/// The level a player may play: every level up to the first one not cleared.
bool isExtremeUnlocked(int number, int cleared) =>
    number >= 1 && number <= extremeLevels.length && number <= cleared + 1;
