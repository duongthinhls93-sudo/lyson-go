import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbols.dart' as intl;
import 'package:intl/intl.dart' as intl;

/// Chữ có sẵn của Flutter (lịch chọn ngày, nút quay lại, chép và dán) bằng đúng hai thứ tiếng của app.
/// GlobalMaterialLocalizations.delegates kèm khoảng 80 thứ tiếng, làm khách phải tải thêm khi mở lần đầu.
const flutterTexts = <LocalizationsDelegate<dynamic>>[
  _Texts<CupertinoLocalizations>(_cupertino),
  _Texts<MaterialLocalizations>(_material),
  _Texts<WidgetsLocalizations>(_widgets),
];

class _Texts<T> extends LocalizationsDelegate<T> {
  final T Function(String language) make;
  const _Texts(this.make);

  @override
  bool isSupported(Locale locale) => const ['vi', 'en'].contains(locale.languageCode);

  @override
  Future<T> load(Locale locale) {
    initializeDateFormattingCustom(locale: _en, symbols: intl.en_USSymbols, patterns: intl.en_USPatterns);
    initializeDateFormattingCustom(locale: 'vi', symbols: _viDates, patterns: _viPatterns);
    return SynchronousFuture(make(locale.languageCode));
  }

  @override
  bool shouldReload(_Texts<T> old) => false;
}

WidgetsLocalizations _widgets(String language) =>
    language == 'vi' ? const WidgetsLocalizationVi() : const WidgetsLocalizationEn();

/// Tên bộ ngày tháng tiếng Anh có sẵn trong thư viện intl.
const _en = 'en_US';

MaterialLocalizations _material(String l) {
  final d = l == 'vi' ? 'vi' : _en;
  return (l == 'vi' ? MaterialLocalizationVi.new : MaterialLocalizationEn.new)(
    localeName: l,
    fullYearFormat: intl.DateFormat.y(d),
    compactDateFormat: intl.DateFormat.yMd(d),
    shortDateFormat: intl.DateFormat.yMMMd(d),
    mediumDateFormat: intl.DateFormat.MMMEd(d),
    longDateFormat: intl.DateFormat.yMMMMEEEEd(d),
    yearMonthFormat: intl.DateFormat.yMMMM(d),
    shortMonthDayFormat: intl.DateFormat.MMMd(d),
    decimalFormat: intl.NumberFormat.decimalPattern(l),
    twoDigitZeroPaddedFormat: intl.NumberFormat('00', l),
  );
}

CupertinoLocalizations _cupertino(String l) {
  final d = l == 'vi' ? 'vi' : _en;
  return (l == 'vi' ? CupertinoLocalizationVi.new : CupertinoLocalizationEn.new)(
    localeName: l,
    fullYearFormat: intl.DateFormat.y(d),
    dayFormat: intl.DateFormat.d(d),
    weekdayFormat: intl.DateFormat.E(d),
    mediumDateFormat: intl.DateFormat.MMMEd(d),
    singleDigitHourFormat: intl.DateFormat('HH', d),
    singleDigitMinuteFormat: intl.DateFormat.m(d),
    doubleDigitMinuteFormat: intl.DateFormat('mm', d),
    singleDigitSecondFormat: intl.DateFormat.s(d),
    decimalFormat: intl.NumberFormat.decimalPattern(l),
  );
}

// Chép từ flutter_localizations 3.27.4 (generated_date_localizations.dart), phần tiếng Việt.
final _viDates = intl.DateSymbols(
  NAME: 'vi',
  ERAS: const <String>['Trước CN', 'Sau CN'],
  ERANAMES: const <String>['Trước Thiên Chúa', 'Sau Công Nguyên'],
  NARROWMONTHS: const <String>['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'],
  STANDALONENARROWMONTHS: const <String>['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'],
  MONTHS: const <String>[
    'tháng 1',
    'tháng 2',
    'tháng 3',
    'tháng 4',
    'tháng 5',
    'tháng 6',
    'tháng 7',
    'tháng 8',
    'tháng 9',
    'tháng 10',
    'tháng 11',
    'tháng 12'
  ],
  STANDALONEMONTHS: const <String>[
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12'
  ],
  SHORTMONTHS: const <String>[
    'thg 1',
    'thg 2',
    'thg 3',
    'thg 4',
    'thg 5',
    'thg 6',
    'thg 7',
    'thg 8',
    'thg 9',
    'thg 10',
    'thg 11',
    'thg 12'
  ],
  STANDALONESHORTMONTHS: const <String>[
    'Thg 1',
    'Thg 2',
    'Thg 3',
    'Thg 4',
    'Thg 5',
    'Thg 6',
    'Thg 7',
    'Thg 8',
    'Thg 9',
    'Thg 10',
    'Thg 11',
    'Thg 12'
  ],
  WEEKDAYS: const <String>['Chủ Nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy'],
  STANDALONEWEEKDAYS: const <String>['Chủ Nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy'],
  SHORTWEEKDAYS: const <String>['CN', 'Th 2', 'Th 3', 'Th 4', 'Th 5', 'Th 6', 'Th 7'],
  STANDALONESHORTWEEKDAYS: const <String>['CN', 'Th 2', 'Th 3', 'Th 4', 'Th 5', 'Th 6', 'Th 7'],
  NARROWWEEKDAYS: const <String>['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'],
  STANDALONENARROWWEEKDAYS: const <String>['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'],
  SHORTQUARTERS: const <String>['Q1', 'Q2', 'Q3', 'Q4'],
  QUARTERS: const <String>['Quý 1', 'Quý 2', 'Quý 3', 'Quý 4'],
  AMPMS: const <String>['SA', 'CH'],
  DATEFORMATS: const <String>['EEEE, d MMMM, y', 'd MMMM, y', 'd MMM, y', 'dd/MM/y'],
  TIMEFORMATS: const <String>['HH:mm:ss zzzz', 'HH:mm:ss z', 'HH:mm:ss', 'HH:mm'],
  FIRSTDAYOFWEEK: 0,
  WEEKENDRANGE: const <int>[
    5,
    6,
  ],
  FIRSTWEEKCUTOFFDAY: 6,
  DATETIMEFORMATS: const <String>['{0} {1}', '{0} {1}', '{0}, {1}', '{0}, {1}'],
);

const _viPatterns = <String, String>{
  'd': 'd',
  'E': 'ccc',
  'EEEE': 'cccc',
  'LLL': 'LLL',
  'LLLL': 'LLLL',
  'M': 'L',
  'Md': 'dd/M',
  'MEd': 'EEE, dd/M',
  'MMM': 'LLL',
  'MMMd': 'd MMM',
  'MMMEd': 'EEE, d MMM',
  'MMMM': 'LLLL',
  'MMMMd': 'd MMMM',
  'MMMMEEEEd': 'EEEE, d MMMM',
  'QQQ': 'QQQ',
  'QQQQ': 'QQQQ',
  'y': 'y',
  'yM': 'M/y',
  'yMd': 'd/M/y',
  'yMEd': 'EEE, dd/M/y',
  'yMMM': 'MMM y',
  'yMMMd': 'd MMM, y',
  'yMMMEd': 'EEE, d MMM, y',
  'yMMMM': "MMMM 'năm' y",
  'yMMMMd': 'd MMMM, y',
  'yMMMMEEEEd': 'EEEE, d MMMM, y',
  'yQQQ': 'QQQ y',
  'yQQQQ': "QQQQ 'năm' y",
  'H': 'HH',
  'Hm': 'H:mm',
  'Hms': 'HH:mm:ss',
  'j': 'HH',
  'jm': 'H:mm',
  'jms': 'HH:mm:ss',
  'jmv': 'HH:mm v',
  'jmz': 'HH:mm z',
  'jz': 'HH z',
  'm': 'm',
  'ms': 'mm:ss',
  's': 's',
  'v': 'v',
  'z': 'z',
  'zzzz': 'zzzz',
  'ZZZZ': 'ZZZZ',
};
