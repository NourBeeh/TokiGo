import 'package:flutter/material.dart';

import 'package:tokigo/core/theme/tokigo_colors.dart';
import 'package:tokigo/core/theme/app_radius.dart';
import 'package:tokigo/core/theme/app_spacing.dart';
import 'package:tokigo/core/theme/app_typography.dart';
import 'package:tokigo/core/widgets/pressable.dart';
import 'package:tokigo/l10n/app_localizations.dart';
import 'package:tokigo/features/home/domain/explore_catalog.dart';
import 'package:tokigo/features/search/domain/country_airport_suggestions.dart';

/// One suggestion entry shared by every picker sheet.
@immutable
class PickerEntry {
  const PickerEntry({
    required this.code,
    required this.name,
    this.country,
    this.countryCode,
    this.isPopular = false,
    this.isCustom = false,
  });

  /// IATA / city key used in the search form.
  final String code;

  /// Display name ("Cairo International", "Downtown Dubai"…).
  final String name;

  final String? country;
  final String? countryCode;

  final bool isPopular;

  /// True when the traveller typed this value themselves because it was
  /// not in the curated list (see [airportEntryForQuery] /
  /// [cityEntryForQuery]). The tile labels it as an entered value.
  final bool isCustom;
}

/// Short badge shown in a picker tile's leading box.
///
/// Airports keep their IATA code (`DXB`). Cities use the initials of their
/// name words, skipping small connectors (`New York` → `NY`,
/// `Abu Dhabi` → `AD`), because the first two letters of the first word
/// alone mislabel multi-word cities (`NE` for New York). When those
/// initials would just repeat one letter (`Sharm El Sheikh` → `SS`), the
/// first word's opening letters (`SH`) identify the place better. A
/// single-word city uses its first two letters (`Cairo` → `CA`).
///
/// Never throws on short or empty codes/names.
String pickerBadgeFor(PickerEntry entry) {
  final String code = entry.code.trim();
  if (RegExp(r'^[A-Za-z]{3}$').hasMatch(code)) {
    return code.toUpperCase();
  }
  final String source = entry.name.trim().isNotEmpty ? entry.name : code;
  final List<String> words = source
      .trim()
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return '';

  const Set<String> connectors = <String>{
    'el',
    'al',
    'the',
    'de',
    'do',
    'da',
    'del',
    'la',
    'le',
    'am',
    'an',
    'and',
  };
  final List<String> meaningful = words
      .where(
        (String word) =>
            !connectors.contains(_badgeLetters(word).toLowerCase()),
      )
      .toList();
  final List<String> usable = meaningful.isEmpty ? words : meaningful;

  String firstLetters(String word, int count) {
    final String letters = _badgeLetters(word);
    if (letters.isEmpty) return '';
    return letters.substring(
      0,
      count < letters.length ? count : letters.length,
    );
  }

  if (usable.length == 1) {
    return firstLetters(usable.first, 2).toUpperCase();
  }
  final StringBuffer initials = StringBuffer();
  for (final String word in usable.take(3)) {
    initials.write(firstLetters(word, 1));
  }
  final String result = initials.toString().toUpperCase();
  final bool allSameLetter =
      result.length > 1 &&
      result.split('').every((String letter) => letter == result[0]);
  if (allSameLetter) {
    return firstLetters(usable.first, 2).toUpperCase();
  }
  return result;
}

/// Letters of [word] with common accented variants folded to their base
/// letter, so badges stay plain (`Göreme` → `GO`, `São` → `S`).
String _badgeLetters(String word) {
  const Map<String, String> folded = <String, String>{
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'ã': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ç': 'c',
    'ñ': 'n',
  };
  final StringBuffer buffer = StringBuffer();
  for (final String char in word.toLowerCase().split('')) {
    final String letter = folded[char] ?? char;
    if (RegExp(r'^[a-z]$').hasMatch(letter)) buffer.write(letter);
  }
  if (buffer.isNotEmpty) return buffer.toString();
  // No Latin letters (e.g. an Arabic free-text city): keep the word's own
  // letters so the badge is not blank.
  return word
      .split('')
      .where((String char) => RegExp(r'^\p{L}$', unicode: true).hasMatch(char))
      .join()
      .toLowerCase();
}

/// Builds a custom airport entry from a traveller's typed query, or null
/// when it is not a plausible IATA code (exactly three letters once
/// spaces and digits are taken out). This lets any airport outside
/// [kAirports] still be searched instead of hitting a dead-end list.
PickerEntry? airportEntryForQuery(String query) {
  final String code = query.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
  if (code.length != 3) return null;
  return PickerEntry(code: code, name: code, isCustom: true);
}

/// Builds a custom city entry from a traveller's typed query, or null for
/// an empty/overlong query. The name is kept exactly as typed (collapsed
/// whitespace only); the code is a lower-case slug of it.
PickerEntry? cityEntryForQuery(String query) {
  final String name = query.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (name.isEmpty || name.length > 60) return null;
  final String slug = name
      .toLowerCase()
      .replaceAll(RegExp(r'[_-]+'), ' ')
      .replaceAll(RegExp(r'[^\sa-z0-9\u0600-\u06FF]'), '')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
  if (slug.isEmpty) return null;
  return PickerEntry(code: slug, name: name, isCustom: true);
}

/// True when [origin] and [destination] name the same route endpoint
/// (case- and whitespace-insensitive). Two empty values are not a route.
bool isSameRouteCode(String origin, String destination) {
  final String from = origin.trim().toUpperCase();
  return from.isNotEmpty && from == destination.trim().toUpperCase();
}

const List<PickerEntry> kAirports = <PickerEntry>[
  PickerEntry(
    code: 'CAI',
    name: 'Cairo International',
    country: 'Egypt',
    isPopular: true,
  ),
  PickerEntry(
    code: 'DXB',
    name: 'Dubai International',
    country: 'UAE',
    isPopular: true,
  ),
  PickerEntry(
    code: 'RUH',
    name: 'Riyadh King Khalid',
    country: 'Saudi Arabia',
    isPopular: true,
  ),
  PickerEntry(
    code: 'JED',
    name: 'Jeddah King Abdulaziz',
    country: 'Saudi Arabia',
    isPopular: true,
  ),
  PickerEntry(code: 'HRG', name: 'Hurghada International', country: 'Egypt'),
  PickerEntry(code: 'SSH', name: 'Sharm El Sheikh', country: 'Egypt'),
  PickerEntry(code: 'LXR', name: 'Luxor International', country: 'Egypt'),
  PickerEntry(code: 'ASW', name: 'Aswan International', country: 'Egypt'),
  PickerEntry(code: 'HBE', name: 'Alexandria Borg El Arab', country: 'Egypt'),
  PickerEntry(
    code: 'LHR',
    name: 'London Heathrow',
    country: 'United Kingdom',
    isPopular: true,
  ),
  PickerEntry(code: 'CDG', name: 'Paris Charles de Gaulle', country: 'France'),
  PickerEntry(
    code: 'IST',
    name: 'Istanbul Airport',
    country: 'Turkey',
    isPopular: true,
  ),
  PickerEntry(code: 'FCO', name: 'Rome Fiumicino', country: 'Italy'),
  PickerEntry(
    code: 'JFK',
    name: 'New York John F. Kennedy',
    country: 'USA',
    isPopular: true,
  ),
  PickerEntry(code: 'DOH', name: 'Doha Hamad', country: 'Qatar'),
  PickerEntry(code: 'AMM', name: 'Amman Queen Alia', country: 'Jordan'),
  PickerEntry(code: 'ATH', name: 'Athens International', country: 'Greece'),
  PickerEntry(code: 'BKK', name: 'Bangkok Suvarnabhumi', country: 'Thailand'),
  PickerEntry(code: 'SIN', name: 'Singapore Changi', country: 'Singapore'),
  PickerEntry(code: 'HND', name: 'Tokyo Haneda', country: 'Japan'),
  // --- Expanded catalogue: Gulf & Middle East ---
  PickerEntry(
    code: 'AUH',
    name: 'Abu Dhabi International',
    country: 'UAE',
    isPopular: true,
  ),
  PickerEntry(code: 'SHJ', name: 'Sharjah International', country: 'UAE'),
  PickerEntry(
    code: 'DMM',
    name: 'King Fahd International',
    country: 'Saudi Arabia',
  ),
  PickerEntry(code: 'KWI', name: 'Kuwait International', country: 'Kuwait'),
  PickerEntry(code: 'MCT', name: 'Muscat International', country: 'Oman'),
  PickerEntry(code: 'BAH', name: 'Bahrain International', country: 'Bahrain'),
  PickerEntry(
    code: 'BEY',
    name: 'Beirut Rafic Hariri International',
    country: 'Lebanon',
  ),
  PickerEntry(code: 'TLV', name: 'Ben Gurion', country: 'Israel'),
  PickerEntry(code: 'LCA', name: 'Larnaca International', country: 'Cyprus'),
  // --- Expanded catalogue: Europe ---
  PickerEntry(
    code: 'FRA',
    name: 'Frankfurt am Main',
    country: 'Germany',
    isPopular: true,
  ),
  PickerEntry(code: 'MUC', name: 'Munich', country: 'Germany'),
  PickerEntry(
    code: 'MAD',
    name: 'Madrid Barajas',
    country: 'Spain',
    isPopular: true,
  ),
  PickerEntry(code: 'BCN', name: 'Barcelona El Prat', country: 'Spain'),
  PickerEntry(code: 'AGP', name: 'Malaga Costa del Sol', country: 'Spain'),
  PickerEntry(
    code: 'LIS',
    name: 'Lisbon Humberto Delgado',
    country: 'Portugal',
  ),
  PickerEntry(code: 'OPO', name: 'Porto', country: 'Portugal'),
  PickerEntry(
    code: 'AMS',
    name: 'Amsterdam Schiphol',
    country: 'Netherlands',
    isPopular: true,
  ),
  PickerEntry(code: 'BRU', name: 'Brussels', country: 'Belgium'),
  PickerEntry(code: 'PRG', name: 'Vaclav Havel Prague', country: 'Czechia'),
  PickerEntry(code: 'VIE', name: 'Vienna International', country: 'Austria'),
  PickerEntry(code: 'ZRH', name: 'Zurich', country: 'Switzerland'),
  PickerEntry(code: 'GVA', name: 'Geneva', country: 'Switzerland'),
  PickerEntry(code: 'WAW', name: 'Warsaw Chopin', country: 'Poland'),
  PickerEntry(code: 'BUD', name: 'Budapest Ferenc Liszt', country: 'Hungary'),
  PickerEntry(code: 'OTP', name: 'Bucharest Henri Coanda', country: 'Romania'),
  PickerEntry(code: 'SOF', name: 'Sofia', country: 'Bulgaria'),
  PickerEntry(code: 'ZAG', name: 'Zagreb', country: 'Croatia'),
  PickerEntry(code: 'DBV', name: 'Dubrovnik', country: 'Croatia'),
  PickerEntry(code: 'KEF', name: 'Keflavik Reykjavik', country: 'Iceland'),
  PickerEntry(code: 'OSL', name: 'Oslo Gardermoen', country: 'Norway'),
  PickerEntry(code: 'ARN', name: 'Stockholm Arlanda', country: 'Sweden'),
  PickerEntry(code: 'CPH', name: 'Copenhagen Kastrup', country: 'Denmark'),
  PickerEntry(code: 'HEL', name: 'Helsinki Vantaa', country: 'Finland'),
  PickerEntry(code: 'DUB', name: 'Dublin', country: 'Ireland'),
  PickerEntry(code: 'MLA', name: 'Malta International', country: 'Malta'),
  PickerEntry(code: 'SKG', name: 'Thessaloniki', country: 'Greece'),
  PickerEntry(code: 'JTR', name: 'Santorini Thira', country: 'Greece'),
  PickerEntry(code: 'HER', name: 'Heraklion Crete', country: 'Greece'),
  PickerEntry(code: 'AYT', name: 'Antalya', country: 'Turkey'),
  PickerEntry(code: 'ESB', name: 'Ankara Esenboga', country: 'Turkey'),
  // --- Expanded catalogue: Asia & Oceania ---
  PickerEntry(code: 'NRT', name: 'Tokyo Narita', country: 'Japan'),
  PickerEntry(code: 'KIX', name: 'Kansai International', country: 'Japan'),
  PickerEntry(
    code: 'ICN',
    name: 'Seoul Incheon',
    country: 'South Korea',
    isPopular: true,
  ),
  PickerEntry(code: 'PEK', name: 'Beijing Capital', country: 'China'),
  PickerEntry(code: 'PVG', name: 'Shanghai Pudong', country: 'China'),
  PickerEntry(
    code: 'HKG',
    name: 'Hong Kong International',
    country: 'Hong Kong',
  ),
  PickerEntry(code: 'TPE', name: 'Taiwan Taoyuan', country: 'Taiwan'),
  PickerEntry(
    code: 'KUL',
    name: 'Kuala Lumpur International',
    country: 'Malaysia',
    isPopular: true,
  ),
  PickerEntry(code: 'DPS', name: 'Denpasar Bali', country: 'Indonesia'),
  PickerEntry(
    code: 'CGK',
    name: 'Jakarta Soekarno-Hatta',
    country: 'Indonesia',
  ),
  PickerEntry(
    code: 'DEL',
    name: 'Delhi Indira Gandhi International',
    country: 'India',
  ),
  PickerEntry(
    code: 'BOM',
    name: 'Mumbai Chhatrapati Shivaji',
    country: 'India',
  ),
  PickerEntry(code: 'MAA', name: 'Chennai International', country: 'India'),
  PickerEntry(code: 'MLE', name: 'Male Velana', country: 'Maldives'),
  PickerEntry(code: 'CMB', name: 'Colombo Bandaranaike', country: 'Sri Lanka'),
  PickerEntry(code: 'KTM', name: 'Kathmandu Tribhuvan', country: 'Nepal'),
  PickerEntry(
    code: 'SYD',
    name: 'Sydney Kingsford Smith',
    country: 'Australia',
    isPopular: true,
  ),
  PickerEntry(code: 'MEL', name: 'Melbourne', country: 'Australia'),
  PickerEntry(code: 'BNE', name: 'Brisbane', country: 'Australia'),
  PickerEntry(code: 'AKL', name: 'Auckland', country: 'New Zealand'),
  PickerEntry(code: 'NAN', name: 'Nadi International', country: 'Fiji'),
  // --- Expanded catalogue: Americas ---
  PickerEntry(
    code: 'LAX',
    name: 'Los Angeles International',
    country: 'USA',
    isPopular: true,
  ),
  PickerEntry(code: 'SFO', name: 'San Francisco International', country: 'USA'),
  PickerEntry(code: 'MIA', name: 'Miami International', country: 'USA'),
  PickerEntry(code: 'MCO', name: 'Orlando International', country: 'USA'),
  PickerEntry(code: 'ORD', name: "Chicago O'Hare", country: 'USA'),
  PickerEntry(code: 'ATL', name: 'Atlanta Hartsfield Jackson', country: 'USA'),
  PickerEntry(code: 'LAS', name: 'Las Vegas Harry Reid', country: 'USA'),
  PickerEntry(code: 'HNL', name: 'Honolulu Daniel K. Inouye', country: 'USA'),
  PickerEntry(code: 'CUN', name: 'Cancun International', country: 'Mexico'),
  PickerEntry(
    code: 'MEX',
    name: 'Mexico City International',
    country: 'Mexico',
  ),
  PickerEntry(code: 'HAV', name: 'Havana Jose Marti', country: 'Cuba'),
  PickerEntry(code: 'PTY', name: 'Panama City Tocumen', country: 'Panama'),
  PickerEntry(code: 'GIG', name: 'Rio de Janeiro Galeao', country: 'Brazil'),
  PickerEntry(code: 'GRU', name: 'Sao Paulo Guarulhos', country: 'Brazil'),
  PickerEntry(code: 'EZE', name: 'Buenos Aires Ezeiza', country: 'Argentina'),
  PickerEntry(
    code: 'SCL',
    name: 'Santiago Arturo Merino Benitez',
    country: 'Chile',
  ),
  PickerEntry(code: 'LIM', name: 'Lima Jorge Chavez', country: 'Peru'),
  PickerEntry(code: 'BOG', name: 'Bogota El Dorado', country: 'Colombia'),
  // --- Expanded catalogue: Africa ---
  PickerEntry(code: 'RAK', name: 'Marrakech Menara', country: 'Morocco'),
  PickerEntry(code: 'CMN', name: 'Casablanca Mohammed V', country: 'Morocco'),
  PickerEntry(code: 'TUN', name: 'Tunis Carthage', country: 'Tunisia'),
  PickerEntry(code: 'ALG', name: 'Algiers International', country: 'Algeria'),
  PickerEntry(code: 'NBO', name: 'Nairobi Jomo Kenyatta', country: 'Kenya'),
  PickerEntry(
    code: 'CPT',
    name: 'Cape Town International',
    country: 'South Africa',
  ),
  PickerEntry(
    code: 'JNB',
    name: 'Johannesburg OR Tambo',
    country: 'South Africa',
  ),
  PickerEntry(code: 'ADD', name: 'Addis Ababa Bole', country: 'Ethiopia'),
  PickerEntry(code: 'ZNZ', name: 'Zanzibar', country: 'Tanzania'),
  PickerEntry(
    code: 'MRU',
    name: 'Mauritius International',
    country: 'Mauritius',
  ),
];

/// Best-known primary airport from the app's curated picker catalogue.
/// Country is only a starting suggestion; travellers can always change it.
///
/// Manual-country suggestions from
/// `country_airport_suggestions.dart` win first; the picker-only map below
/// extends that to the expanded catalogue's countries without widening
/// what the manual-country selector accepts.
PickerEntry? suggestedAirportForCountryCode(String? countryCode) {
  final String? normalized = countryCode?.trim().toUpperCase();
  final String? airportCode =
      suggestedAirportCodeForCountry(countryCode) ??
      _pickerAirportSuggestionByCountry[normalized];
  if (airportCode == null) return null;
  for (final airport in kAirports) {
    if (airport.code == airportCode) return airport;
  }
  return null;
}

/// Picker-only country → primary airport suggestions for countries beyond
/// the manual-country list. Kept in sync with [kAirports] entries above.
const Map<String, String> _pickerAirportSuggestionByCountry = <String, String>{
  'MA': 'RAK',
  'TN': 'TUN',
  'DZ': 'ALG',
  'ES': 'MAD',
  'PT': 'LIS',
  'NL': 'AMS',
  'BE': 'BRU',
  'CZ': 'PRG',
  'AT': 'VIE',
  'DE': 'FRA',
  'CH': 'ZRH',
  'PL': 'WAW',
  'HU': 'BUD',
  'RO': 'OTP',
  'BG': 'SOF',
  'HR': 'ZAG',
  'IS': 'KEF',
  'NO': 'OSL',
  'SE': 'ARN',
  'DK': 'CPH',
  'FI': 'HEL',
  'IE': 'DUB',
  'MT': 'MLA',
  'CY': 'LCA',
  'KR': 'ICN',
  'CN': 'PEK',
  'HK': 'HKG',
  'TW': 'TPE',
  'MY': 'KUL',
  'ID': 'CGK',
  'IN': 'DEL',
  'MV': 'MLE',
  'LK': 'CMB',
  'NP': 'KTM',
  'MX': 'MEX',
  'CU': 'HAV',
  'PA': 'PTY',
  'BR': 'GRU',
  'AR': 'EZE',
  'CL': 'SCL',
  'PE': 'LIM',
  'CO': 'BOG',
  'KE': 'NBO',
  'ZA': 'CPT',
  'TZ': 'ZNZ',
  'MU': 'MRU',
  'ET': 'ADD',
  'AU': 'SYD',
  'NZ': 'AKL',
  'FJ': 'NAN',
  'KW': 'KWI',
  'LB': 'BEY',
  'OM': 'MCT',
  'BH': 'BAH',
  'IL': 'TLV',
};

/// City entries for hotel/car search, merged from the app's existing city
/// sources instead of a second hand-kept mini list:
///
/// 1. the bundled Explore catalog ([kExploreCities], 92 cities), and
/// 2. the backend-canonical cities (`GET /geo/cities` seeds) that the
///    Explore catalog does not carry.
///
/// Codes keep the historical space-slug shape (`sharm el sheikh`) that the
/// alias table below is keyed by. Popular flags preserve the previous
/// picker behaviour (the curated Home rail cities plus the old popular
/// five surface first).
final List<PickerEntry> kCities = _buildPickerCities();

/// Country name (as written in the Explore catalog) → ISO-3166 alpha-2,
/// so a catalog city becomes a full picker entry with a country code.
const Map<String, String> _pickerCountryCodes = <String, String>{
  'Egypt': 'EG',
  'Morocco': 'MA',
  'Tunisia': 'TN',
  'Turkey': 'TR',
  'United Arab Emirates': 'AE',
  'Qatar': 'QA',
  'Oman': 'OM',
  'Jordan': 'JO',
  'France': 'FR',
  'Italy': 'IT',
  'Spain': 'ES',
  'Portugal': 'PT',
  'United Kingdom': 'GB',
  'Netherlands': 'NL',
  'Czechia': 'CZ',
  'Austria': 'AT',
  'Germany': 'DE',
  'Switzerland': 'CH',
  'Greece': 'GR',
  'Iceland': 'IS',
  'Norway': 'NO',
  'Sweden': 'SE',
  'Denmark': 'DK',
  'Finland': 'FI',
  'Hungary': 'HU',
  'Japan': 'JP',
  'South Korea': 'KR',
  'Thailand': 'TH',
  'Singapore': 'SG',
  'Indonesia': 'ID',
  'Malaysia': 'MY',
  'Hong Kong': 'HK',
  'China': 'CN',
  'India': 'IN',
  'Maldives': 'MV',
  'Sri Lanka': 'LK',
  'Nepal': 'NP',
  'United States': 'US',
  'Mexico': 'MX',
  'Cuba': 'CU',
  'Panama': 'PA',
  'Brazil': 'BR',
  'Argentina': 'AR',
  'Peru': 'PE',
  'Colombia': 'CO',
  'Chile': 'CL',
  'South Africa': 'ZA',
  'Kenya': 'KE',
  'Tanzania': 'TZ',
  'Mauritius': 'MU',
  'Australia': 'AU',
  'New Zealand': 'NZ',
  'Fiji': 'FJ',
};

/// Backend-canonical cities (`backend/src/common/market/city-coordinates`)
/// that are not in the Explore catalog, with their ISO country codes.
const List<PickerEntry> _backendOnlyPickerCities = <PickerEntry>[
  PickerEntry(
    code: 'new cairo',
    name: 'New Cairo',
    country: 'Egypt',
    countryCode: 'EG',
  ),
  PickerEntry(
    code: 'marsa alam',
    name: 'Marsa Alam',
    country: 'Egypt',
    countryCode: 'EG',
  ),
  PickerEntry(
    code: 'marsa matruh',
    name: 'Marsa Matruh',
    country: 'Egypt',
    countryCode: 'EG',
  ),
  PickerEntry(
    code: 'mansoura',
    name: 'Mansoura',
    country: 'Egypt',
    countryCode: 'EG',
  ),
  PickerEntry(
    code: 'riyadh',
    name: 'Riyadh',
    country: 'Saudi Arabia',
    countryCode: 'SA',
    isPopular: true,
  ),
  PickerEntry(
    code: 'jeddah',
    name: 'Jeddah',
    country: 'Saudi Arabia',
    countryCode: 'SA',
  ),
  PickerEntry(
    code: 'kuwait city',
    name: 'Kuwait City',
    country: 'Kuwait',
    countryCode: 'KW',
  ),
  PickerEntry(
    code: 'antalya',
    name: 'Antalya',
    country: 'Turkey',
    countryCode: 'TR',
  ),
];

List<PickerEntry> _buildPickerCities() {
  const Set<String> legacyPopularCodes = <String>{
    'cairo',
    'dubai',
    'riyadh',
    'istanbul',
    'london',
  };
  final List<PickerEntry> entries = <PickerEntry>[];
  final Set<String> seenNames = <String>{};
  void add(PickerEntry entry) {
    if (seenNames.add(entry.name.trim().toLowerCase())) {
      entries.add(entry);
    }
  }

  for (final ExploreCity city in kExploreCities) {
    final String code = city.id.replaceAll('_', ' ');
    add(
      PickerEntry(
        code: code,
        name: city.name,
        country: city.country,
        countryCode: _pickerCountryCodes[city.country],
        isPopular:
            curatedHomeCityIds.contains(city.id) ||
            legacyPopularCodes.contains(code),
      ),
    );
  }
  for (final PickerEntry entry in _backendOnlyPickerCities) {
    add(entry);
  }
  return List<PickerEntry>.unmodifiable(entries);
}

/// Premium autocomplete bottom sheet for airports/cities.
///
/// Opens over any search form; returns the picked [PickerEntry] through
/// [onSelected]. Search filters by code, name and country. When
/// [customEntryBuilder] is given, a typed value that is not in [entries]
/// is offered as a custom entry (see [airportEntryForQuery] /
/// [cityEntryForQuery]) so destinations outside the curated lists are
/// still selectable.
Future<void> showPickerSheet(
  BuildContext context, {
  required String title,
  required List<PickerEntry> entries,
  required ValueChanged<PickerEntry> onSelected,
  PickerEntry? Function(String query)? customEntryBuilder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.tokigoColors.surface,
    builder: (context) => _PickerSheet(
      title: title,
      entries: entries,
      onSelected: onSelected,
      customEntryBuilder: customEntryBuilder,
    ),
  );
}

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.entries,
    required this.onSelected,
    this.customEntryBuilder,
  });

  final String title;
  final List<PickerEntry> entries;
  final ValueChanged<PickerEntry> onSelected;
  final PickerEntry? Function(String query)? customEntryBuilder;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PickerEntry> get _filtered {
    if (_query.trim().isEmpty) {
      final popular = widget.entries.where((e) => e.isPopular).toList();
      final rest = widget.entries.where((e) => !e.isPopular).toList();
      return <PickerEntry>[...popular, ...rest];
    }
    final q = _normalize(_query);
    return widget.entries.where((e) {
      final haystacks = <String>[
        e.code,
        e.name,
        e.country ?? '',
        e.countryCode ?? '',
        ..._aliasesFor(e.code),
      ];
      return haystacks.any((h) => _normalize(h).contains(q));
    }).toList();
  }

  /// The traveller's typed value as a selectable entry, when a custom
  /// builder was supplied and the value is not already a listed entry
  /// (same code, or same name as the query).
  PickerEntry? get _customEntry {
    final PickerEntry? Function(String query)? builder =
        widget.customEntryBuilder;
    if (builder == null || _query.trim().isEmpty) return null;
    final PickerEntry? candidate = builder(_query);
    if (candidate == null) return null;
    final String query = _normalize(_query);
    final bool duplicate = widget.entries.any(
      (PickerEntry e) =>
          _normalize(e.code) == _normalize(candidate.code) ||
          _normalize(e.name) == query,
    );
    return duplicate ? null : candidate;
  }

  static String _normalize(String value) {
    var v = value.toLowerCase().trim();
    v = v.replaceAll(RegExp(r'\s+'), ' ');
    v = v.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    v = v
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    return v;
  }

  static const Map<String, List<String>> _aliases = <String, List<String>>{
    'CAI': <String>['القاهرة', 'cairo'],
    'DXB': <String>['دبي', 'dubai'],
    'RUH': <String>['الرياض', 'riyadh'],
    'JED': <String>['جدة', 'jeddah'],
    'HRG': <String>['الغردقة', 'hurghada'],
    'SSH': <String>['شرم الشيخ', 'sharm el sheikh'],
    'LXR': <String>['الأقصر', 'luxor'],
    'ASW': <String>['أسوان', 'aswan'],
    'HBE': <String>['الإسكندرية', 'alexandria'],
    'LHR': <String>['لندن', 'london'],
    'CDG': <String>['باريس', 'paris'],
    'IST': <String>['إسطنبول', 'istanbul'],
    'FCO': <String>['روما', 'rome'],
    'JFK': <String>['نيويورك', 'new york'],
    'DOH': <String>['الدوحة', 'doha'],
    'AMM': <String>['عمان', 'amman'],
    'ATH': <String>['أثينا', 'athens'],
    'BKK': <String>['بانكوك', 'bangkok'],
    'SIN': <String>['سنغافورة', 'singapore'],
    'HND': <String>['طوكيو', 'tokyo'],
    'cairo': <String>['القاهرة'],
    'dubai': <String>['دبي'],
    'riyadh': <String>['الرياض'],
    'jeddah': <String>['جدة'],
    'hurghada': <String>['الغردقة'],
    'sharm el sheikh': <String>['شرم الشيخ'],
    'luxor': <String>['الأقصر'],
    'aswan': <String>['أسوان'],
    'alexandria': <String>['الإسكندرية'],
    'istanbul': <String>['إسطنبول'],
    'london': <String>['لندن'],
    'paris': <String>['باريس'],
    'rome': <String>['روما'],
    'athens': <String>['أثينا'],
    'doha': <String>['الدوحة'],
    'amman': <String>['عمان'],
    'new york': <String>['نيويورك'],
    'bangkok': <String>['بانكوك'],
    // --- Expanded airports: Arabic names so they are findable in Arabic ---
    'AUH': <String>['أبوظبي', 'ابو ظبي'],
    'SHJ': <String>['الشارقة'],
    'DMM': <String>['الدمام'],
    'KWI': <String>['الكويت', 'مدينة الكويت'],
    'MCT': <String>['مسقط'],
    'BAH': <String>['البحرين'],
    'BEY': <String>['بيروت'],
    'TLV': <String>['تل أبيب'],
    'FRA': <String>['فرانكفورت'],
    'MUC': <String>['ميونيخ'],
    'MAD': <String>['مدريد'],
    'BCN': <String>['برشلونة'],
    'AGP': <String>['ملقا'],
    'LIS': <String>['لشبونة'],
    'OPO': <String>['بورتو'],
    'AMS': <String>['أمستردام'],
    'BRU': <String>['بروكسل'],
    'PRG': <String>['براغ'],
    'VIE': <String>['فيينا'],
    'ZRH': <String>['زيورخ'],
    'GVA': <String>['جنيف'],
    'WAW': <String>['وارسو'],
    'BUD': <String>['بودابست'],
    'OTP': <String>['بوخارست'],
    'SOF': <String>['صوفيا'],
    'ZAG': <String>['زغرب'],
    'DBV': <String>['دوبروفنيك'],
    'KEF': <String>['ريكيافيك'],
    'OSL': <String>['أوسلو'],
    'ARN': <String>['ستوكهولم'],
    'CPH': <String>['كوبنهاغن'],
    'HEL': <String>['هلسنكي'],
    'DUB': <String>['دبلن'],
    'MLA': <String>['مالطا'],
    'SKG': <String>['ثيسالونيكي'],
    'JTR': <String>['سانتوريني'],
    'HER': <String>['كريت', 'هيراكليون'],
    'AYT': <String>['أنطاليا'],
    'ESB': <String>['أنقرة'],
    'NRT': <String>['طوكيو', 'ناريتا'],
    'KIX': <String>['أوساكا'],
    'ICN': <String>['سيول'],
    'PEK': <String>['بكين'],
    'PVG': <String>['شنغهاي'],
    'HKG': <String>['هونغ كونغ'],
    'TPE': <String>['تايبيه'],
    'KUL': <String>['كوالالمبور'],
    'DPS': <String>['بالي', 'دينباسار'],
    'CGK': <String>['جاكرتا'],
    'DEL': <String>['دلهي', 'نيودلهي'],
    'BOM': <String>['مومباي'],
    'MAA': <String>['تشيناي'],
    'MLE': <String>['المالديف'],
    'CMB': <String>['كولومبو'],
    'KTM': <String>['كاتماندو'],
    'SYD': <String>['سيدني'],
    'MEL': <String>['ملبورن'],
    'BNE': <String>['بريزبان'],
    'AKL': <String>['أوكلاند'],
    'NAN': <String>['فيجي'],
    'LAX': <String>['لوس أنجلوس'],
    'SFO': <String>['سان فرانسيسكو'],
    'MIA': <String>['ميامي'],
    'MCO': <String>['أورلاندو'],
    'ORD': <String>['شيكاغو'],
    'ATL': <String>['أتلانتا'],
    'LAS': <String>['لاس فيغاس'],
    'HNL': <String>['هونولولو'],
    'CUN': <String>['كانكون'],
    'MEX': <String>['مكسيكو', 'مكسيكو سيتي'],
    'HAV': <String>['هافانا'],
    'PTY': <String>['بنما'],
    'GIG': <String>['ريو دي جانيرو'],
    'GRU': <String>['ساو باولو'],
    'EZE': <String>['بوينس آيرس'],
    'SCL': <String>['سانتياغو'],
    'LIM': <String>['ليما'],
    'BOG': <String>['بوغوتا'],
    'RAK': <String>['مراكش'],
    'CMN': <String>['الدار البيضاء'],
    'TUN': <String>['تونس'],
    'ALG': <String>['الجزائر'],
    'NBO': <String>['نيروبي'],
    'CPT': <String>['كيب تاون'],
    'JNB': <String>['جوهانسبرغ'],
    'ADD': <String>['أديس أبابا'],
    'ZNZ': <String>['زنجبار'],
    'MRU': <String>['موريشيوس'],
    // --- Expanded cities: Arabic names (keys are the space-slug codes) ---
    'marrakech': <String>['مراكش'],
    'casablanca': <String>['الدار البيضاء'],
    'fes': <String>['فاس'],
    'tunis': <String>['تونس'],
    'goreme': <String>['غوريميه'],
    'abu dhabi': <String>['أبوظبي', 'ابو ظبي'],
    'muscat': <String>['مسقط'],
    'petra': <String>['البتراء'],
    'nice': <String>['نيس'],
    'lyon': <String>['ليون'],
    'venice': <String>['البندقية'],
    'milan': <String>['ميلانو'],
    'florence': <String>['فلورنسا'],
    'naples': <String>['نابولي'],
    'barcelona': <String>['برشلونة'],
    'madrid': <String>['مدريد'],
    'seville': <String>['إشبيلية'],
    'lisbon': <String>['لشبونة'],
    'porto': <String>['بورتو'],
    'edinburgh': <String>['إدنبرة'],
    'amsterdam': <String>['أمستردام'],
    'prague': <String>['براغ'],
    'vienna': <String>['فيينا'],
    'berlin': <String>['برلين'],
    'munich': <String>['ميونيخ'],
    'zurich': <String>['زيورخ'],
    'santorini': <String>['سانتوريني'],
    'reykjavik': <String>['ريكيافيك'],
    'oslo': <String>['أوسلو'],
    'stockholm': <String>['ستوكهولم'],
    'copenhagen': <String>['كوبنهاغن'],
    'helsinki': <String>['هلسنكي'],
    'budapest': <String>['بودابست'],
    'tokyo': <String>['طوكيو'],
    'kyoto': <String>['كيوتو'],
    'osaka': <String>['أوساكا'],
    'seoul': <String>['سيول'],
    'denpasar': <String>['بالي', 'دينباسار'],
    'jakarta': <String>['جاكرتا'],
    'kuala lumpur': <String>['كوالالمبور'],
    'hong kong': <String>['هونغ كونغ'],
    'shanghai': <String>['شنغهاي'],
    'beijing': <String>['بكين'],
    'agra': <String>['أغرا'],
    'new delhi': <String>['نيودلهي'],
    'male': <String>['المالديف'],
    'colombo': <String>['كولومبو'],
    'kathmandu': <String>['كاتماندو'],
    'singapore': <String>['سنغافورة'],
    'los angeles': <String>['لوس أنجلوس'],
    'san francisco': <String>['سان فرانسيسكو'],
    'miami': <String>['ميامي'],
    'las vegas': <String>['لاس فيغاس'],
    'honolulu': <String>['هونولولو'],
    'cancun': <String>['كانكون'],
    'mexico city': <String>['مكسيكو سيتي', 'مكسيكو'],
    'havana': <String>['هافانا'],
    'panama city': <String>['بنما'],
    'rio de janeiro': <String>['ريو دي جانيرو'],
    'sao paulo': <String>['ساو باولو'],
    'buenos aires': <String>['بوينس آيرس'],
    'lima': <String>['ليما'],
    'cusco': <String>['كوسكو'],
    'cartagena': <String>['كارتاخينا'],
    'santiago': <String>['سانتياغو'],
    'cape town': <String>['كيب تاون'],
    'johannesburg': <String>['جوهانسبرغ'],
    'nairobi': <String>['نيروبي'],
    'zanzibar city': <String>['زنجبار'],
    'port louis': <String>['بورت لويس'],
    'sydney': <String>['سيدني'],
    'melbourne': <String>['ملبورن'],
    'brisbane': <String>['بريزبان'],
    'queenstown': <String>['كوينزتاون'],
    'auckland': <String>['أوكلاند'],
    'suva': <String>['سوفا'],
    'new cairo': <String>['القاهرة الجديدة'],
    'marsa alam': <String>['مرسى علم'],
    'marsa matruh': <String>['مرسى مطروح'],
    'mansoura': <String>['المنصورة'],
    'kuwait city': <String>['مدينة الكويت', 'الكويت'],
    'antalya': <String>['أنطاليا'],
  };

  static List<String> _aliasesFor(String code) =>
      _aliases[code] ?? const <String>[];

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.forLight();
    final l10n = AppLocalizations.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final double bottomInset = media.viewInsets.bottom;
    final results = _filtered;
    final PickerEntry? customEntry = _customEntry;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        // Cap the sheet at 85% of the height that is ACTUALLY available — the
        // screen minus the keyboard. The host's Scaffold already shortens the
        // body when the keyboard is up (so the inset is 0 there), but the same
        // sheet can be opened from a root-navigator page, where the inset is
        // live; subtracting it here keeps both hosts overflow-free.
        constraints: BoxConstraints(
          // The same 90% cap the filter sheet uses; only the keyboard inset is
          // subtracted here, because this sheet is hosted by the root
          // navigator where the inset is live.
          maxHeight: (media.size.height - bottomInset) * 0.9,
        ),
        child: Material(
          color: context.tokigoColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // The same grab handle as the filter sheet, so every bottom
              // sheet shares one exit affordance.
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.tokigoColors.hairlineStrong,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: typography.title.copyWith(
                        color: context.tokigoColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                      autofocus: false,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: l10n?.pickerSearchHint ?? 'Search…',
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              // Tight fit: the list always takes every pixel the header leaves,
              // so it can never collapse — keyboard or not.
              Expanded(
                child: results.isEmpty && customEntry == null
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxxl),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Text(
                            l10n?.pickerNoMatches ?? 'No matches',
                            style: typography.body.copyWith(
                              color: context.tokigoColors.textTertiary,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount:
                            results.length + (customEntry != null ? 1 : 0),
                        itemBuilder: (context, index) {
                          final bool isCustomTile =
                              customEntry != null && index == 0;
                          final PickerEntry entry = isCustomTile
                              ? customEntry
                              : results[index - (customEntry != null ? 1 : 0)];
                          return _PickerTile(
                            entry: entry,
                            onTap: () {
                              Navigator.of(context).pop();
                              widget.onSelected(entry);
                            },
                          );
                        },
                      ),
              ),
              SizedBox(height: media.padding.bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({required this.entry, required this.onTap});

  final PickerEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.forLight();
    return Pressable.wrap(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.tokigoColors.brandContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Center(
                    child: Text(
                      pickerBadgeFor(entry),
                      style: typography.captionSemibold.copyWith(
                        color: context.tokigoColors.brand,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              entry.name,
                              style: typography.bodyLargeMedium.copyWith(
                                color: context.tokigoColors.textPrimary,
                              ),
                            ),
                          ),
                          if (entry.isPopular)
                            Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: context.tokigoColors.starFill,
                            ),
                        ],
                      ),
                      if (entry.isCustom)
                        Text(
                          AppLocalizations.of(context)?.pickerUseEnteredValue ??
                              'Use entered value',
                          style: typography.caption.copyWith(
                            color: context.tokigoColors.textTertiary,
                          ),
                        )
                      else if (entry.country != null)
                        Text(
                          '${entry.country} · ${entry.code}',
                          style: typography.caption.copyWith(
                            color: context.tokigoColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
