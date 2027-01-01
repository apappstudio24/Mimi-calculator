import 'dart:math' as math;

/// One unit, for example Meter. [factor] says how many base units it is.
/// Units that are not a simple multiple (temperature, mileage) give their own
/// conversion functions.
class UnitDef {
  UnitDef(this.name, this.symbol, this.factor, {this.toBaseFn, this.fromBaseFn});

  final String name;
  final String symbol;
  final double factor;
  final double Function(double)? toBaseFn;
  final double Function(double)? fromBaseFn;

  double toBase(double x) => toBaseFn != null ? toBaseFn!(x) : x * factor;
  double fromBase(double b) => fromBaseFn != null ? fromBaseFn!(b) : b / factor;
}

class UnitCategory {
  UnitCategory(this.id, this.units, this.defaults, {this.allowNegative = false});

  final String id;
  final List<UnitDef> units;
  final List<int> defaults;
  final bool allowNegative;
}

double _reciprocal(double x) => x == 0 ? double.nan : 100 / x;

final Map<String, UnitCategory> kUnitCategories = <String, UnitCategory>{
  'length': UnitCategory('length', <UnitDef>[
    UnitDef('Millimeter', 'mm', 0.001),
    UnitDef('Centimeter', 'cm', 0.01),
    UnitDef('Meter', 'm', 1),
    UnitDef('Kilometer', 'km', 1000),
    UnitDef('Inch', 'in', 0.0254),
    UnitDef('Foot', 'ft', 0.3048),
    UnitDef('Yard', 'yd', 0.9144),
    UnitDef('Mile', 'mi', 1609.344),
    UnitDef('Nautical mile', 'nmi', 1852),
  ], <int>[2, 3, 5]),
  'mass': UnitCategory('mass', <UnitDef>[
    UnitDef('Milligram', 'mg', 0.000001),
    UnitDef('Gram', 'g', 0.001),
    UnitDef('Kilogram', 'kg', 1),
    UnitDef('Tonne', 't', 1000),
    UnitDef('Quintal', 'q', 100),
    UnitDef('Ounce', 'oz', 0.028349523125),
    UnitDef('Pound', 'lb', 0.45359237),
    UnitDef('Stone', 'st', 6.35029318),
  ], <int>[2, 1, 6]),
  'area': UnitCategory('area', <UnitDef>[
    UnitDef('Square millimeter', 'mm²', 0.000001),
    UnitDef('Square centimeter', 'cm²', 0.0001),
    UnitDef('Square meter', 'm²', 1),
    UnitDef('Hectare', 'ha', 10000),
    UnitDef('Square kilometer', 'km²', 1000000),
    UnitDef('Square inch', 'in²', 0.00064516),
    UnitDef('Square foot', 'ft²', 0.09290304),
    UnitDef('Square yard', 'yd²', 0.83612736),
    UnitDef('Acre', 'ac', 4046.8564224),
    UnitDef('Square mile', 'mi²', 2589988.110336),
  ], <int>[2, 6, 8]),
  'time': UnitCategory('time', <UnitDef>[
    UnitDef('Nanosecond', 'ns', 1e-9),
    UnitDef('Microsecond', 'µs', 1e-6),
    UnitDef('Millisecond', 'ms', 0.001),
    UnitDef('Second', 's', 1),
    UnitDef('Minute', 'min', 60),
    UnitDef('Hour', 'h', 3600),
    UnitDef('Day', 'd', 86400),
    UnitDef('Week', 'wk', 604800),
    UnitDef('Month', 'mo', 2629800),
    UnitDef('Year', 'yr', 31557600),
    UnitDef('Decade', 'dec', 315576000),
  ], <int>[5, 4, 3]),
  'data': UnitCategory('data', <UnitDef>[
    UnitDef('Bit', 'bit', 0.125),
    UnitDef('Byte', 'B', 1),
    UnitDef('Kilobyte', 'KB', 1024),
    UnitDef('Megabyte', 'MB', 1048576),
    UnitDef('Gigabyte', 'GB', 1073741824),
    UnitDef('Terabyte', 'TB', 1099511627776),
    UnitDef('Petabyte', 'PB', 1125899906842624),
  ], <int>[4, 3, 2]),
  'volume': UnitCategory('volume', <UnitDef>[
    UnitDef('Milliliter', 'mL', 0.001),
    UnitDef('Liter', 'L', 1),
    UnitDef('Cubic meter', 'm³', 1000),
    UnitDef('Cubic centimeter', 'cm³', 0.001),
    UnitDef('Teaspoon (US)', 'tsp', 0.00492892159375),
    UnitDef('Tablespoon (US)', 'tbsp', 0.01478676478125),
    UnitDef('Fluid ounce (US)', 'fl oz', 0.0295735295625),
    UnitDef('Cup (US)', 'cup', 0.2365882365),
    UnitDef('Pint (US)', 'pt', 0.473176473),
    UnitDef('Quart (US)', 'qt', 0.946352946),
    UnitDef('Gallon (US)', 'gal', 3.785411784),
    UnitDef('Gallon (UK)', 'gal UK', 4.54609),
  ], <int>[1, 0, 10]),
  'speed': UnitCategory('speed', <UnitDef>[
    UnitDef('Meter per second', 'm/s', 1),
    UnitDef('Kilometer per hour', 'km/h', 1 / 3.6),
    UnitDef('Mile per hour', 'mph', 0.44704),
    UnitDef('Knot', 'kn', 1852 / 3600),
    UnitDef('Foot per second', 'ft/s', 0.3048),
    UnitDef('Mach', 'Ma', 340.29),
  ], <int>[1, 0, 2]),
  'temperature': UnitCategory(
    'temperature',
    <UnitDef>[
      UnitDef('Celsius', '°C', 1),
      UnitDef('Fahrenheit', '°F', 1,
          toBaseFn: (double f) => (f - 32) * 5 / 9, fromBaseFn: (double c) => c * 9 / 5 + 32),
      UnitDef('Kelvin', 'K', 1,
          toBaseFn: (double k) => k - 273.15, fromBaseFn: (double c) => c + 273.15),
    ],
    <int>[0, 1, 2],
    allowNegative: true,
  ),
  'energy': UnitCategory('energy', <UnitDef>[
    UnitDef('Joule', 'J', 1),
    UnitDef('Kilojoule', 'kJ', 1000),
    UnitDef('Calorie', 'cal', 4.184),
    UnitDef('Kilocalorie', 'kcal', 4184),
    UnitDef('Watt hour', 'Wh', 3600),
    UnitDef('Kilowatt hour', 'kWh', 3600000),
    UnitDef('British thermal unit', 'BTU', 1055.05585262),
    UnitDef('Foot pound', 'ft·lbf', 1.3558179483314),
    UnitDef('Electronvolt', 'eV', 1.602176634e-19),
  ], <int>[0, 1, 3]),
  'pressure': UnitCategory('pressure', <UnitDef>[
    UnitDef('Pascal', 'Pa', 1),
    UnitDef('Kilopascal', 'kPa', 1000),
    UnitDef('Megapascal', 'MPa', 1000000),
    UnitDef('Bar', 'bar', 100000),
    UnitDef('Millibar', 'mbar', 100),
    UnitDef('Atmosphere', 'atm', 101325),
    UnitDef('Pound per square inch', 'psi', 6894.757293168),
    UnitDef('Millimeter of mercury', 'mmHg', 133.322387415),
    UnitDef('Inch of mercury', 'inHg', 3386.389),
  ], <int>[3, 6, 1]),
  'power': UnitCategory('power', <UnitDef>[
    UnitDef('Watt', 'W', 1),
    UnitDef('Kilowatt', 'kW', 1000),
    UnitDef('Megawatt', 'MW', 1000000),
    UnitDef('Horsepower', 'hp', 745.69987158227),
    UnitDef('Metric horsepower', 'PS', 735.49875),
    UnitDef('BTU per hour', 'BTU/h', 0.29307107),
    UnitDef('Kilocalorie per hour', 'kcal/h', 1.163),
  ], <int>[0, 1, 3]),
  'force': UnitCategory('force', <UnitDef>[
    UnitDef('Newton', 'N', 1),
    UnitDef('Kilonewton', 'kN', 1000),
    UnitDef('Kilogram force', 'kgf', 9.80665),
    UnitDef('Pound force', 'lbf', 4.4482216152605),
    UnitDef('Dyne', 'dyn', 0.00001),
  ], <int>[0, 2, 3]),
  'angle': UnitCategory(
    'angle',
    <UnitDef>[
      UnitDef('Degree', '°', 1),
      UnitDef('Radian', 'rad', 180 / math.pi),
      UnitDef('Gradian', 'grad', 0.9),
      UnitDef('Arcminute', '′', 1 / 60),
      UnitDef('Arcsecond', '″', 1 / 3600),
      UnitDef('Turn', 'turn', 360),
    ],
    <int>[0, 1, 2],
    allowNegative: true,
  ),
  'frequency': UnitCategory('frequency', <UnitDef>[
    UnitDef('Hertz', 'Hz', 1),
    UnitDef('Kilohertz', 'kHz', 1000),
    UnitDef('Megahertz', 'MHz', 1000000),
    UnitDef('Gigahertz', 'GHz', 1000000000),
    UnitDef('Revolutions per minute', 'RPM', 1 / 60),
    UnitDef('Radian per second', 'rad/s', 1 / (2 * math.pi)),
  ], <int>[0, 1, 2]),
  'gold': UnitCategory('gold', <UnitDef>[
    UnitDef('Milligram', 'mg', 0.001),
    UnitDef('Gram', 'g', 1),
    UnitDef('Kilogram', 'kg', 1000),
    UnitDef('Pavan / Sovereign (8 g)', 'pavan', 8),
    UnitDef('Tola', 'tola', 11.6638038),
    UnitDef('Troy ounce', 'oz t', 31.1034768),
    UnitDef('Ounce', 'oz', 28.349523125),
    UnitDef('Carat', 'ct', 0.2),
  ], <int>[1, 3, 4]),
  'land': UnitCategory('land', <UnitDef>[
    UnitDef('Square foot', 'sq ft', 1),
    UnitDef('Square meter', 'sq m', 10.7639104167),
    UnitDef('Square yard', 'sq yd', 9),
    UnitDef('Cent', 'cent', 435.6),
    UnitDef('Ground', 'ground', 2400),
    UnitDef('Kuzhi', 'kuzhi', 144),
    UnitDef('Acre', 'acre', 43560),
    UnitDef('Hectare', 'ha', 107639.104167),
    UnitDef('Veli (about 6.17 acre)', 'veli', 268765.2),
  ], <int>[0, 3, 4]),
  'fuel': UnitCategory('fuel', <UnitDef>[
    UnitDef('Kilometer per liter', 'km/L', 1),
    UnitDef('Liter per 100 km', 'L/100km', 1, toBaseFn: _reciprocal, fromBaseFn: _reciprocal),
    UnitDef('Miles per gallon (US)', 'mpg US', 0.4251437075),
    UnitDef('Miles per gallon (UK)', 'mpg UK', 0.3540061899),
  ], <int>[0, 1, 2]),
};
