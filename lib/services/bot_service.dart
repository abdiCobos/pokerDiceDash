// Bot seat names (the poker bots' play lives in poker_bot_ai.dart).
const List<String> kFamousBotNames = [
  'Doyle',     // Doyle Brunson
  'Stu',       // Stu Ungar
  'Phil',      // Phil Ivey
  'Daniel',    // Daniel Negreanu
  'Johnny',    // Johnny Chan
  'Vanessa',   // Vanessa Rousso
  'Amarillo',  // Amarillo Slim
  'Fedor',     // Fedor Holz
  'Gus',       // Gus Hansen
  'Patrik',    // Patrik Antonius
  'Antonio',   // Antonio Esfandiari
  'Erik',      // Erik Seidel
  'Liv',       // Liv Boeree
];

String getBotName(int index) {
  if (index < 0) return 'Bot';
  return kFamousBotNames[index % kFamousBotNames.length];
}
