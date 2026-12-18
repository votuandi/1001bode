/// Phrases that make an answer depend on where the other answers are
/// ("Cả A và B đều đúng"), so shuffling A–D would break it (US-14-AC3).
///
/// Add or remove lines here; nothing else needs to change. Each phrase is
/// written in lower case with single spaces and is matched as whole words
/// anywhere in an answer, ignoring capitals and extra spaces. `#` stands
/// for one answer letter, A to D.
const optionLockPhrases = <String>[
  'cả # và #',
  'cả #, #',
  '#, # đều',
  '# và # đều',
  '#, # và #',
  'tất cả các đáp án',
  'tất cả các phương án',
  'tất cả đều đúng',
  'tất cả đều sai',
  'không có đáp án nào',
  'không có phương án nào',
  'cả hai đáp án',
  'cả hai phương án',
  'cả ba đáp án',
  'cả ba phương án',
  'các đáp án trên',
  'các phương án trên',
];
