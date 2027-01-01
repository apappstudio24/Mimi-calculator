import 'package:flutter/material.dart';

import 'currency_page.dart';
import 'date_pages.dart';
import 'emi_page.dart';
import 'growth_page.dart';
import 'health_pages.dart';
import 'money_pages.dart';
import 'numeral_page.dart';
import 'size_page.dart';
import 'timezone_page.dart';
import 'unit_page.dart';

/// One tile of the converter menu.
class ConverterDef {
  const ConverterDef(this.icon, this.titleKey, this.builder);

  /// Name of the icon file: assets/icons/ic_<icon>.svg
  final String icon;
  final String titleKey;
  final WidgetBuilder builder;
}

Widget _unit(String id) => UnitPage(categoryId: id);

/// All converters in the order they appear in the menu.
final List<ConverterDef> kConverters = <ConverterDef>[
  ConverterDef('currency', 'c_currency', (BuildContext _) => const CurrencyPage()),
  ConverterDef('length', 'c_length', (BuildContext _) => _unit('length')),
  ConverterDef('mass', 'c_mass', (BuildContext _) => _unit('mass')),
  ConverterDef('area', 'c_area', (BuildContext _) => _unit('area')),
  ConverterDef('time', 'c_time', (BuildContext _) => _unit('time')),
  ConverterDef('data', 'c_data', (BuildContext _) => _unit('data')),
  ConverterDef('discount', 'c_discount', (BuildContext _) => const DiscountPage()),
  ConverterDef('volume', 'c_volume', (BuildContext _) => _unit('volume')),
  ConverterDef('numeral_system', 'c_numeral', (BuildContext _) => const NumeralPage()),
  ConverterDef('speed', 'c_speed', (BuildContext _) => _unit('speed')),
  ConverterDef('temperature', 'c_temperature', (BuildContext _) => _unit('temperature')),
  ConverterDef('bmi', 'c_bmi', (BuildContext _) => const BmiPage()),
  ConverterDef('gst', 'c_gst', (BuildContext _) => const GstPage()),
  ConverterDef('emi', 'c_emi', (BuildContext _) => const EmiPage()),
  ConverterDef('interest', 'c_interest', (BuildContext _) => const GrowthPage(mode: GrowthMode.simple)),
  ConverterDef('sip', 'c_sip', (BuildContext _) => const GrowthPage(mode: GrowthMode.sip)),
  ConverterDef('fd', 'c_fd', (BuildContext _) => const GrowthPage(mode: GrowthMode.fd)),
  ConverterDef('rd', 'c_rd', (BuildContext _) => const GrowthPage(mode: GrowthMode.rd)),
  ConverterDef('compound_interest', 'c_compound', (BuildContext _) => const GrowthPage(mode: GrowthMode.compound)),
  ConverterDef('loan_eligibility', 'c_loan', (BuildContext _) => const LoanEligibilityPage()),
  ConverterDef('percentage', 'c_percentage', (BuildContext _) => const PercentagePage()),
  ConverterDef('bill_split', 'c_split', (BuildContext _) => const BillSplitPage()),
  ConverterDef('gold', 'c_gold', (BuildContext _) => _unit('gold')),
  ConverterDef('land', 'c_land', (BuildContext _) => _unit('land')),
  ConverterDef('fuel', 'c_fuel', (BuildContext _) => _unit('fuel')),
  ConverterDef('calorie', 'c_calorie', (BuildContext _) => const CaloriePage()),
  ConverterDef('water', 'c_water', (BuildContext _) => const WaterPage()),
  ConverterDef('age', 'c_age', (BuildContext _) => const AgePage()),
  ConverterDef('time_zone', 'c_timezone', (BuildContext _) => const TimeZonePage()),
  ConverterDef('size', 'c_size', (BuildContext _) => const SizePage()),
  ConverterDef('energy', 'c_energy', (BuildContext _) => _unit('energy')),
  ConverterDef('ideal_weight', 'c_ideal', (BuildContext _) => const IdealWeightPage()),
  ConverterDef('body_fat', 'c_bodyfat', (BuildContext _) => const BodyFatPage()),
  ConverterDef('heart_rate', 'c_heart', (BuildContext _) => const HeartRatePage()),
  ConverterDef('sleep', 'c_sleep', (BuildContext _) => const SleepPage()),
  ConverterDef('pressure', 'c_pressure', (BuildContext _) => _unit('pressure')),
  ConverterDef('power', 'c_power', (BuildContext _) => _unit('power')),
  ConverterDef('force', 'c_force', (BuildContext _) => _unit('force')),
  ConverterDef('angle', 'c_angle', (BuildContext _) => _unit('angle')),
  ConverterDef('frequency', 'c_frequency', (BuildContext _) => _unit('frequency')),
  ConverterDef('date_difference', 'c_datediff', (BuildContext _) => const DateDiffPage()),
];
