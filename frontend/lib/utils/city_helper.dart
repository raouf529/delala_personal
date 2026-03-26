class CityHelper {
  // Map of Algerian cities to their IDs
  static const Map<String, int> cityToIdMap = {
    "Adrar": 1,
    "Chlef": 2,
    "Laghouat": 3,
    "Oum El Bouaghi": 4,
    "Batna": 5,
    "Béjaïa": 6,
    "Biskra": 7,
    "Béchar": 8,
    "Blida": 9,
    "Bouira": 10,
    "Tamanrasset": 11,
    "Tébessa": 12,
    "Tlemcen": 13,
    "Tiaret": 14,
    "Tizi Ouzou": 15,
    "Algiers": 16,
    "Djelfa": 17,
    "Jijel": 18,
    "Sétif": 19,
    "Saïda": 20,
    "Skikda": 21,
    "Sidi Bel Abbès": 22,
    "Annaba": 23,
    "Guelma": 24,
    "Constantine": 25,
    "Médéa": 26,
    "Mostaganem": 27,
    "M'Sila": 28,
    "Mascara": 29,
    "Ouargla": 30,
    "Oran": 31,
    "El Bayadh": 32,
    "Illizi": 33,
    "Bordj Bou Arréridj": 34,
    "Boumerdès": 35,
    "El Tarf": 36,
    "Tindouf": 37,
    "Tissemsilt": 38,
    "El Oued": 39,
    "Khenchela": 40,
    "Souk Ahras": 41,
    "Tipaza": 42,
    "Mila": 43,
    "Aïn Defla": 44,
    "Naâma": 45,
    "Aïn Témouchent": 46,
    "Ghardaïa": 47,
    "Relizane": 48,
    "El M'Ghair": 49,
    "El Menia": 50,
    "Ouled Djellal": 51,
    "Bordj Badji Mokhtar": 52,
    "Béni Abbès": 53,
    "Timimoun": 54,
    "Touggourt": 55,
    "Djanet": 56,
    "In Salah": 57,
    "In Guezzam": 58,
  };

  // Get city ID from city name
  static int? getCityId(String cityName) {
    if (cityName == 'Select your city') return null;
    return cityToIdMap[cityName];
  }

  // Get city name from ID
  static String? getCityName(int? cityId) {
    if (cityId == null) return null;
    return cityToIdMap.entries
        .firstWhere(
          (entry) => entry.value == cityId,
          orElse: () => const MapEntry('', 0),
        )
        .key;
  }

  // Get all city names as a list
  static List<String> getAllCities() {
    return ['Select your city', ...cityToIdMap.keys];
  }
}