import '../../../core/services/language.dart';

const _weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];

const _englishDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String dayLabel(DateTime d) => say('${_weekdays[d.weekday - 1]}, ${d.day}/${d.month}/${d.year}',
    '${_englishDays[d.weekday - 1]}, ${dayMonth(d.day, d.month)} ${d.year}');
