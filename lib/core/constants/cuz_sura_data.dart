/// Juz and surah page mapping (604-page Mushaf)

/// Juz info: each juz 20 pages (30th juz 24 pages)
class CuzInfo {
  final int number;
  final int startPage;
  final int endPage;
  final int pageCount;

  const CuzInfo({
    required this.number,
    required this.startPage,
    required this.endPage,
    required this.pageCount,
  });
}

/// Surah info: start and end page in Mushaf
class SuraInfo {
  final int number;
  final String nameTr;
  final int startPage;
  final int endPage;

  const SuraInfo({
    required this.number,
    required this.nameTr,
    required this.startPage,
    required this.endPage,
  });

  int get pageCount => endPage - startPage + 1;
}

/// 30 juz: 20 pages each for 1-29, 30th juz 24 pages (581-604)
const List<CuzInfo> cuzList = [
  CuzInfo(number: 1, startPage: 1, endPage: 20, pageCount: 20),
  CuzInfo(number: 2, startPage: 21, endPage: 40, pageCount: 20),
  CuzInfo(number: 3, startPage: 41, endPage: 60, pageCount: 20),
  CuzInfo(number: 4, startPage: 61, endPage: 80, pageCount: 20),
  CuzInfo(number: 5, startPage: 81, endPage: 100, pageCount: 20),
  CuzInfo(number: 6, startPage: 101, endPage: 120, pageCount: 20),
  CuzInfo(number: 7, startPage: 121, endPage: 140, pageCount: 20),
  CuzInfo(number: 8, startPage: 141, endPage: 160, pageCount: 20),
  CuzInfo(number: 9, startPage: 161, endPage: 180, pageCount: 20),
  CuzInfo(number: 10, startPage: 181, endPage: 200, pageCount: 20),
  CuzInfo(number: 11, startPage: 201, endPage: 220, pageCount: 20),
  CuzInfo(number: 12, startPage: 221, endPage: 240, pageCount: 20),
  CuzInfo(number: 13, startPage: 241, endPage: 260, pageCount: 20),
  CuzInfo(number: 14, startPage: 261, endPage: 280, pageCount: 20),
  CuzInfo(number: 15, startPage: 281, endPage: 300, pageCount: 20),
  CuzInfo(number: 16, startPage: 301, endPage: 320, pageCount: 20),
  CuzInfo(number: 17, startPage: 321, endPage: 340, pageCount: 20),
  CuzInfo(number: 18, startPage: 341, endPage: 360, pageCount: 20),
  CuzInfo(number: 19, startPage: 361, endPage: 380, pageCount: 20),
  CuzInfo(number: 20, startPage: 381, endPage: 400, pageCount: 20),
  CuzInfo(number: 21, startPage: 401, endPage: 420, pageCount: 20),
  CuzInfo(number: 22, startPage: 421, endPage: 440, pageCount: 20),
  CuzInfo(number: 23, startPage: 441, endPage: 460, pageCount: 20),
  CuzInfo(number: 24, startPage: 461, endPage: 480, pageCount: 20),
  CuzInfo(number: 25, startPage: 481, endPage: 500, pageCount: 20),
  CuzInfo(number: 26, startPage: 501, endPage: 520, pageCount: 20),
  CuzInfo(number: 27, startPage: 521, endPage: 540, pageCount: 20),
  CuzInfo(number: 28, startPage: 541, endPage: 560, pageCount: 20),
  CuzInfo(number: 29, startPage: 561, endPage: 580, pageCount: 20),
  CuzInfo(number: 30, startPage: 581, endPage: 604, pageCount: 20),
];

const List<SuraInfo> suraList = [
  SuraInfo(number: 2, nameTr: 'Bakara', startPage: 2, endPage: 49),
  SuraInfo(number: 3, nameTr: 'Âl-i İmrân', startPage: 50, endPage: 76),
  SuraInfo(number: 4, nameTr: 'Nisâ', startPage: 77, endPage: 106),
  SuraInfo(number: 5, nameTr: 'Mâide', startPage: 106, endPage: 127),
  SuraInfo(number: 6, nameTr: 'En\'âm', startPage: 128, endPage: 150),
  SuraInfo(number: 7, nameTr: 'A\'râf', startPage: 151, endPage: 176),
  SuraInfo(number: 8, nameTr: 'Enfâl', startPage: 177, endPage: 186),
  SuraInfo(number: 9, nameTr: 'Tevbe', startPage: 187, endPage: 207),
  SuraInfo(number: 10, nameTr: 'Yûnus', startPage: 208, endPage: 221),
  SuraInfo(number: 11, nameTr: 'Hûd', startPage: 221, endPage: 235),
  SuraInfo(number: 12, nameTr: 'Yûsuf', startPage: 235, endPage: 248),
  SuraInfo(number: 13, nameTr: 'Ra\'d', startPage: 249, endPage: 255),
  SuraInfo(number: 14, nameTr: 'İbrâhîm', startPage: 255, endPage: 261),
  SuraInfo(number: 15, nameTr: 'Hicr', startPage: 262, endPage: 267),
  SuraInfo(number: 16, nameTr: 'Nahl', startPage: 267, endPage: 281),
  SuraInfo(number: 17, nameTr: 'İsrâ', startPage: 282, endPage: 293),
  SuraInfo(number: 18, nameTr: 'Kehf', startPage: 293, endPage: 304),
  SuraInfo(number: 19, nameTr: 'Meryem', startPage: 305, endPage: 312),
  SuraInfo(number: 20, nameTr: 'Tâhâ', startPage: 312, endPage: 321),
  SuraInfo(number: 21, nameTr: 'Enbiyâ', startPage: 322, endPage: 331),
  SuraInfo(number: 22, nameTr: 'Hac', startPage: 332, endPage: 341),
  SuraInfo(number: 23, nameTr: 'Mü\'minûn', startPage: 342, endPage: 349),
  SuraInfo(number: 24, nameTr: 'Nûr', startPage: 350, endPage: 359),
  SuraInfo(number: 25, nameTr: 'Furkân', startPage: 359, endPage: 366),
  SuraInfo(number: 26, nameTr: 'Şu\'arâ', startPage: 367, endPage: 376),
  SuraInfo(number: 27, nameTr: 'Neml', startPage: 377, endPage: 385),
  SuraInfo(number: 28, nameTr: 'Kasas', startPage: 385, endPage: 396),
  SuraInfo(number: 29, nameTr: 'Ankebût', startPage: 396, endPage: 404),
  SuraInfo(number: 30, nameTr: 'Rûm', startPage: 404, endPage: 410),
  SuraInfo(number: 31, nameTr: 'Lokmân', startPage: 411, endPage: 414),
  SuraInfo(number: 32, nameTr: 'Secde', startPage: 415, endPage: 417),
  SuraInfo(number: 33, nameTr: 'Ahzâb', startPage: 418, endPage: 427),
  SuraInfo(number: 34, nameTr: 'Sebe\'', startPage: 428, endPage: 434),
  SuraInfo(number: 35, nameTr: 'Fâtır', startPage: 434, endPage: 440),
  SuraInfo(number: 36, nameTr: 'Yâsîn', startPage: 440, endPage: 445),
  SuraInfo(number: 37, nameTr: 'Sâffât', startPage: 446, endPage: 452),
  SuraInfo(number: 38, nameTr: 'Sâd', startPage: 453, endPage: 458),
  SuraInfo(number: 39, nameTr: 'Zümer', startPage: 458, endPage: 467),
  SuraInfo(number: 40, nameTr: 'Mü\'min (Gafir)', startPage: 467, endPage: 476),
  SuraInfo(number: 41, nameTr: 'Fussilet', startPage: 477, endPage: 482),
  SuraInfo(number: 42, nameTr: 'Şûrâ', startPage: 483, endPage: 489),
  SuraInfo(number: 43, nameTr: 'Zuhruf', startPage: 489, endPage: 495),
  SuraInfo(number: 44, nameTr: 'Duhân', startPage: 496, endPage: 498),
  SuraInfo(number: 45, nameTr: 'Câsiye', startPage: 499, endPage: 502),
  SuraInfo(number: 46, nameTr: 'Ahkâf', startPage: 502, endPage: 506),
  SuraInfo(number: 47, nameTr: 'Muhammed', startPage: 507, endPage: 510),
  SuraInfo(number: 48, nameTr: 'Fetih', startPage: 511, endPage: 515),
  SuraInfo(number: 49, nameTr: 'Hucurât', startPage: 515, endPage: 517),
  SuraInfo(number: 50, nameTr: 'Kâf', startPage: 518, endPage: 520),
  SuraInfo(number: 51, nameTr: 'Zâriyât', startPage: 520, endPage: 523),
  SuraInfo(number: 52, nameTr: 'Tûr', startPage: 523, endPage: 525),
  SuraInfo(number: 53, nameTr: 'Necm', startPage: 526, endPage: 528),
  SuraInfo(number: 54, nameTr: 'Kamer', startPage: 528, endPage: 531),
  SuraInfo(number: 55, nameTr: 'Rahmân', startPage: 531, endPage: 534),
  SuraInfo(number: 56, nameTr: 'Vâkı\'a', startPage: 534, endPage: 537),
  SuraInfo(number: 57, nameTr: 'Hadîd', startPage: 537, endPage: 541),
  SuraInfo(number: 58, nameTr: 'Mücâdele', startPage: 542, endPage: 545),
  SuraInfo(number: 59, nameTr: 'Haşr', startPage: 545, endPage: 548),
  SuraInfo(number: 60, nameTr: 'Mümtehine', startPage: 549, endPage: 551),
  SuraInfo(number: 61, nameTr: 'Saf', startPage: 551, endPage: 552),
  SuraInfo(number: 62, nameTr: 'Cuma', startPage: 553, endPage: 554),
  SuraInfo(number: 63, nameTr: 'Münâfikûn', startPage: 554, endPage: 555),
  SuraInfo(number: 64, nameTr: 'Tegâbun', startPage: 556, endPage: 557),
  SuraInfo(number: 65, nameTr: 'Talâk', startPage: 558, endPage: 559),
  SuraInfo(number: 66, nameTr: 'Tahrîm', startPage: 560, endPage: 561),
  SuraInfo(number: 67, nameTr: 'Mülk', startPage: 562, endPage: 564),
  SuraInfo(number: 68, nameTr: 'Kalem', startPage: 564, endPage: 566),
  SuraInfo(number: 69, nameTr: 'Hâkka', startPage: 567, endPage: 568),
  SuraInfo(number: 70, nameTr: 'Meâric', startPage: 568, endPage: 570),
  SuraInfo(number: 71, nameTr: 'Nûh', startPage: 570, endPage: 571),
  SuraInfo(number: 72, nameTr: 'Cin', startPage: 572, endPage: 573),
  SuraInfo(number: 73, nameTr: 'Müzzemmil', startPage: 574, endPage: 575),
  SuraInfo(number: 74, nameTr: 'Müddessir', startPage: 575, endPage: 577),
  SuraInfo(number: 75, nameTr: 'Kıyâme', startPage: 577, endPage: 578),
  SuraInfo(number: 76, nameTr: 'İnsân', startPage: 578, endPage: 580),
  SuraInfo(number: 77, nameTr: 'Mürselât', startPage: 580, endPage: 581),
];
