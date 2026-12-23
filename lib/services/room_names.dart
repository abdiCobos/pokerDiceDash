import 'dart:math';

/// Default names offered when creating a room: made-up casinos, Mexican cantinas and
/// underground games (never a real business, brand or film). The player can still type their own.
class RoomNames {
  static const common = [
    'Casino Luna de Plata',
    'Gran Casino Fortuna',
    'El Palacio del As',
    'Royal Diamante',
    'Casino Neón Azul',
    'La Ruleta de Cristal',
    'Cantina: Guardería de maridos',
    'Cantina El Nopal Feliz',
    'Salón La Última Copa',
    'El Gallo Desvelado',
    'La Tequilera de Doña Chuy',
    'El Sótano de los Faroles',
    'Club Medianoche',
  ];

  /// Easter egg: shows up about once every 100 rooms.
  static const rare = 'Lobos buscando lobita auuu';
  static const rareChance = 0.01;

  static String? _last;

  /// A random name, never the same as the previous one.
  static String pick([Random? random]) {
    final r = random ?? Random();
    if (r.nextDouble() < rareChance && _last != rare) return _last = rare;
    String name;
    do {
      name = common[r.nextInt(common.length)];
    } while (name == _last);
    return _last = name;
  }
}
