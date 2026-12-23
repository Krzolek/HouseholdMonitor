import 'schedule.dart';

class NameHint {
  NameHint(this.name, this.kind) : _plain = plainText(name);

  final String name;
  final MedicineKind kind;
  final String _plain;
}

/// Lower case without accents, so that `zelazo` finds `Żelazo`.
String plainText(String text) {
  const accents = {
    'ą': 'a',
    'ć': 'c',
    'ę': 'e',
    'ł': 'l',
    'ń': 'n',
    'ó': 'o',
    'ś': 's',
    'ź': 'z',
    'ż': 'z',
    'ö': 'o',
    'ü': 'u',
    'ä': 'a',
    'é': 'e',
  };
  return text.toLowerCase().split('').map((c) => accents[c] ?? c).join();
}

/// Names that start with [query], then names with a later word that does.
List<NameHint> matchNames(List<NameHint> hints, String query, {int limit = 8}) {
  final text = plainText(query.trim());
  if (text.length < 2) return const [];
  final first = <NameHint>[];
  final later = <NameHint>[];
  for (final h in hints) {
    if (h._plain == text) continue;
    if (h._plain.startsWith(text)) {
      first.add(h);
    } else if (h._plain.contains(' $text')) {
      later.add(h);
    }
  }
  int shorter(NameHint a, NameHint b) {
    final byLength = a.name.length.compareTo(b.name.length);
    return byLength != 0 ? byLength : a._plain.compareTo(b._plain);
  }

  return [
    ...first..sort(shorter),
    ...later..sort(shorter),
  ].take(limit).toList();
}

/// Common supplements by language. Written for this app.
const supplementNames = {
  'en': [
    'Ashwagandha', 'B vitamins', 'Beta-carotene', 'Biotin', 'Calcium',
    'Chlorella', 'Chondroitin', 'Chromium', 'Cod liver oil', 'Coenzyme Q10',
    'Collagen', 'Copper', 'Cranberry', 'Creatine', 'Curcumin', 'DHA',
    'Electrolytes', 'Evening primrose oil', 'Fibre', 'Flaxseed oil',
    'Folic acid', 'Garlic', 'Ginger', 'Ginkgo', 'Ginseng', 'Glucosamine',
    'Hyaluronic acid', 'Iodine', 'Iron', 'L-carnitine', 'Lactoferrin',
    'Lecithin', 'Lutein', 'Magnesium', 'Magnesium + B6', 'Melatonin',
    'Milk thistle', 'MSM', 'Multivitamin', 'Omega-3', 'Potassium',
    'Prenatal vitamins', 'Probiotic', 'Protein', 'Psyllium', 'Rutin',
    'Selenium', 'Silicon', 'Spirulina', 'Valerian', 'Vitamin A',
    'Vitamin B1', 'Vitamin B12', 'Vitamin B2', 'Vitamin B3', 'Vitamin B6',
    'Vitamin C', 'Vitamin D3', 'Vitamin D3 + K2', 'Vitamin E',
    'Vitamin K2', 'Zinc', //
  ],
  'pl': [
    'Ashwagandha', 'Beta-karoten', 'Białko', 'Biotyna', 'Błonnik', 'Chlorella',
    'Chondroityna', 'Chrom', 'Cynk', 'Czosnek', 'DHA', 'Elektrolity',
    'Glukozamina', 'Imbir', 'Jod', 'Koenzym Q10', 'Kolagen', 'Kozłek lekarski',
    'Kreatyna', 'Krzem', 'Kurkumina', 'Kwas foliowy', 'Kwas hialuronowy',
    'L-karnityna', 'Laktoferyna', 'Lecytyna', 'Luteina', 'Magnez',
    'Magnez + B6', 'Melatonina', 'Miedź', 'Miłorząb', 'MSM', 'Multiwitamina',
    'Olej lniany', 'Olej z wiesiołka', 'Omega-3', 'Ostropest', 'Potas',
    'Probiotyk', 'Rutyna', 'Selen', 'Spirulina', 'Tran', 'Wapń', 'Witamina A',
    'Witamina B1', 'Witamina B12', 'Witamina B2', 'Witamina B3', 'Witamina B6',
    'Witamina C', 'Witamina D3', 'Witamina D3 + K2', 'Witamina E',
    'Witamina K2', 'Witaminy dla kobiet w ciąży', 'Witaminy z grupy B',
    'Żelazo', 'Żeń-szeń', 'Żurawina', //
  ],
};
