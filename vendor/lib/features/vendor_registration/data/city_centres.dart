/// Approximate centre (lat, lng) of the cities the vendor app serves.
/// The map pin starts here for the city the vendor typed, instead of always
/// starting in Ahmedabad. The vendor still moves the pin to the exact shop.
const Map<String, (double, double)> kCityCentres = {
  'ahmedabad': (23.0225, 72.5714),
  'gandhinagar': (23.2156, 72.6369),
  'surat': (21.1702, 72.8311),
  'vadodara': (22.3072, 73.1812),
  'rajkot': (22.3039, 70.8022),
  'bhavnagar': (21.7645, 72.1519),
  'jamnagar': (22.4707, 70.0577),
  'junagadh': (21.5222, 70.4579),
  'anand': (22.5645, 72.9289),
  'nadiad': (22.6916, 72.8634),
  'mehsana': (23.5880, 72.3693),
  'bharuch': (21.7051, 72.9959),
  'navsari': (20.9467, 72.9520),
  'valsad': (20.5992, 72.9342),
  'vapi': (20.3893, 72.9106),
  'morbi': (22.8173, 70.8377),
  'porbandar': (21.6417, 69.6293),
  'bhuj': (23.2419, 69.6669),
};

/// The centre for [city], or null when the city is not in the list.
(double, double)? cityCentre(String city) =>
    kCityCentres[city.trim().toLowerCase()];
