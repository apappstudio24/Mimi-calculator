/// A country or city that can be chosen in the time zone page.
class Place {
  const Place(this.country, this.city, this.zone, this.lat, this.lon);

  final String country;
  final String city;
  final String zone;
  final double lat;
  final double lon;

  String get label => country == city ? country : '$country, $city';
}

const List<Place> kPlaces = <Place>[
  Place('India', 'Chennai', 'Asia/Kolkata', 13.08, 80.27),
  Place('Sri Lanka', 'Colombo', 'Asia/Colombo', 6.93, 79.86),
  Place('Nepal', 'Kathmandu', 'Asia/Kathmandu', 27.72, 85.32),
  Place('Bhutan', 'Thimphu', 'Asia/Thimphu', 27.47, 89.64),
  Place('Maldives', 'Male', 'Indian/Maldives', 4.18, 73.51),
  Place('Bangladesh', 'Dhaka', 'Asia/Dhaka', 23.81, 90.41),
  Place('Pakistan', 'Karachi', 'Asia/Karachi', 24.86, 67.01),
  Place('Afghanistan', 'Kabul', 'Asia/Kabul', 34.53, 69.17),
  Place('UAE', 'Dubai', 'Asia/Dubai', 25.20, 55.27),
  Place('Saudi Arabia', 'Riyadh', 'Asia/Riyadh', 24.71, 46.68),
  Place('Qatar', 'Doha', 'Asia/Qatar', 25.29, 51.53),
  Place('Kuwait', 'Kuwait City', 'Asia/Kuwait', 29.38, 47.99),
  Place('Oman', 'Muscat', 'Asia/Muscat', 23.59, 58.41),
  Place('Iran', 'Tehran', 'Asia/Tehran', 35.69, 51.39),
  Place('Israel', 'Jerusalem', 'Asia/Jerusalem', 31.77, 35.22),
  Place('Turkey', 'Istanbul', 'Europe/Istanbul', 41.01, 28.98),
  Place('Myanmar', 'Yangon', 'Asia/Yangon', 16.87, 96.20),
  Place('Thailand', 'Bangkok', 'Asia/Bangkok', 13.76, 100.50),
  Place('Vietnam', 'Hanoi', 'Asia/Ho_Chi_Minh', 21.03, 105.85),
  Place('Malaysia', 'Kuala Lumpur', 'Asia/Kuala_Lumpur', 3.14, 101.69),
  Place('Singapore', 'Singapore', 'Asia/Singapore', 1.35, 103.82),
  Place('Indonesia', 'Jakarta', 'Asia/Jakarta', -6.21, 106.85),
  Place('Philippines', 'Manila', 'Asia/Manila', 14.60, 120.98),
  Place('China', 'Shanghai', 'Asia/Shanghai', 31.23, 121.47),
  Place('Hong Kong', 'Hong Kong', 'Asia/Hong_Kong', 22.32, 114.17),
  Place('Taiwan', 'Taipei', 'Asia/Taipei', 25.03, 121.57),
  Place('South Korea', 'Seoul', 'Asia/Seoul', 37.57, 126.98),
  Place('Japan', 'Tokyo', 'Asia/Tokyo', 35.68, 139.69),
  Place('Australia', 'Sydney', 'Australia/Sydney', -33.87, 151.21),
  Place('Australia', 'Perth', 'Australia/Perth', -31.95, 115.86),
  Place('New Zealand', 'Auckland', 'Pacific/Auckland', -36.85, 174.76),
  Place('Mauritius', 'Port Louis', 'Indian/Mauritius', -20.16, 57.50),
  Place('Russia', 'Moscow', 'Europe/Moscow', 55.76, 37.62),
  Place('Greece', 'Athens', 'Europe/Athens', 37.98, 23.73),
  Place('Poland', 'Warsaw', 'Europe/Warsaw', 52.23, 21.01),
  Place('Sweden', 'Stockholm', 'Europe/Stockholm', 59.33, 18.07),
  Place('Germany', 'Berlin', 'Europe/Berlin', 52.52, 13.40),
  Place('Switzerland', 'Zurich', 'Europe/Zurich', 47.37, 8.54),
  Place('Italy', 'Rome', 'Europe/Rome', 41.90, 12.50),
  Place('France', 'Paris', 'Europe/Paris', 48.86, 2.35),
  Place('Netherlands', 'Amsterdam', 'Europe/Amsterdam', 52.37, 4.90),
  Place('Spain', 'Madrid', 'Europe/Madrid', 40.42, -3.70),
  Place('Portugal', 'Lisbon', 'Europe/Lisbon', 38.72, -9.14),
  Place('United Kingdom', 'London', 'Europe/London', 51.51, -0.13),
  Place('Ireland', 'Dublin', 'Europe/Dublin', 53.35, -6.26),
  Place('Egypt', 'Cairo', 'Africa/Cairo', 30.04, 31.24),
  Place('Kenya', 'Nairobi', 'Africa/Nairobi', -1.29, 36.82),
  Place('South Africa', 'Johannesburg', 'Africa/Johannesburg', -26.20, 28.05),
  Place('Nigeria', 'Lagos', 'Africa/Lagos', 6.52, 3.38),
  Place('Morocco', 'Casablanca', 'Africa/Casablanca', 33.57, -7.59),
  Place('Brazil', 'Sao Paulo', 'America/Sao_Paulo', -23.55, -46.63),
  Place('Argentina', 'Buenos Aires', 'America/Argentina/Buenos_Aires', -34.60, -58.38),
  Place('Chile', 'Santiago', 'America/Santiago', -33.45, -70.67),
  Place('Colombia', 'Bogota', 'America/Bogota', 4.71, -74.07),
  Place('Mexico', 'Mexico City', 'America/Mexico_City', 19.43, -99.13),
  Place('USA', 'New York', 'America/New_York', 40.71, -74.01),
  Place('USA', 'Chicago', 'America/Chicago', 41.88, -87.63),
  Place('USA', 'Denver', 'America/Denver', 39.74, -104.99),
  Place('USA', 'Los Angeles', 'America/Los_Angeles', 34.05, -118.24),
  Place('USA', 'Honolulu', 'Pacific/Honolulu', 21.31, -157.86),
  Place('Canada', 'Toronto', 'America/Toronto', 43.65, -79.38),
  Place('Canada', 'Vancouver', 'America/Vancouver', 49.28, -123.12),
];
