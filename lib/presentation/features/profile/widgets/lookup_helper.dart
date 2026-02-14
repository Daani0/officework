class LookupHelper {
  // Specializations lookup
  static const Map<int, String> _specializations = {
    1: 'General Physician',
    2: 'Cardiologist',
    3: 'Dermatologist',
    4: 'Endocrinologist',
    5: 'Gastroenterologist',
    6: 'Gynecologist',
    7: 'Neurologist',
    8: 'Oncologist',
    9: 'Ophthalmologist',
    10: 'Orthopedic Surgeon',
    11: 'Pediatrician',
    12: 'Psychiatrist',
    13: 'Pulmonologist',
    14: 'Radiologist',
    15: 'Urologist',
  };

  // Countries lookup
  static const Map<int, String> _countries = {
    1: 'India',
    2: 'United States',
    3: 'United Kingdom',
    4: 'Canada',
    5: 'Australia',
  };

  // States lookup
  static const Map<int, String> _states = {
    1: 'Andhra Pradesh',
    2: 'Arunachal Pradesh',
    3: 'Assam',
    4: 'Bihar',
    5: 'Chhattisgarh',
    6: 'Goa',
    7: 'Gujarat',
    8: 'Haryana',
    9: 'Himachal Pradesh',
    10: 'Jharkhand',
    11: 'Karnataka',
    12: 'Kerala',
    13: 'Madhya Pradesh',
    14: 'Maharashtra',
    15: 'Manipur',
    16: 'Meghalaya',
    17: 'Mizoram',
    18: 'Nagaland',
    19: 'Odisha',
    20: 'Punjab',
    21: 'Rajasthan',
    22: 'Sikkim',
    23: 'Tamil Nadu',
    24: 'Telangana',
    25: 'Tripura',
    26: 'Uttar Pradesh',
    27: 'Uttarakhand',
    28: 'West Bengal',
    29: 'Delhi',
  };

  // Get specialization name from ID
  static String getSpecializationName(int? id) {
    if (id == null) return 'Not specified';
    return _specializations[id] ?? 'Unknown Specialization';
  }

  // Get country name from ID
  static String getCountryName(int? id) {
    if (id == null) return 'Not specified';
    return _countries[id] ?? 'Unknown Country';
  }

  // Get state name from ID
  static String getStateName(int? id) {
    if (id == null) return 'Not specified';
    return _states[id] ?? 'Unknown State';
  }

  // Get specialization ID from name (for reverse lookup if needed)
  static int? getSpecializationId(String? name) {
    if (name == null || name.isEmpty) return null;
    return _specializations.entries
        .firstWhere(
          (entry) => entry.value.toLowerCase() == name.toLowerCase(),
          orElse: () => const MapEntry(0, ''),
        )
        .key;
  }

  // Get country ID from name
  static int? getCountryId(String? name) {
    if (name == null || name.isEmpty) return null;
    return _countries.entries
        .firstWhere(
          (entry) => entry.value.toLowerCase() == name.toLowerCase(),
          orElse: () => const MapEntry(0, ''),
        )
        .key;
  }

  // Get state ID from name
  static int? getStateId(String? name) {
    if (name == null || name.isEmpty) return null;
    return _states.entries
        .firstWhere(
          (entry) => entry.value.toLowerCase() == name.toLowerCase(),
          orElse: () => const MapEntry(0, ''),
        )
        .key;
  }
}
