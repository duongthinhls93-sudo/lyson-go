#!/bin/bash
# Hỏi trợ lý hàng loạt câu, in câu trả lời để người đọc chấm.
#   tools/ask_assistant.sh cau_hoi.txt        (mỗi dòng một câu, tiếng Việt)
#   tools/ask_assistant.sh questions.txt en   (tiếng Anh)
set -euo pipefail
file=$(realpath "$1")
cd "$(dirname "$0")/.."
t=test/zz_ask_test.dart
out=$(mktemp)
log=$(mktemp)
trap 'rm -f "$t" "$out" "$log"' EXIT
cat > "$t" <<'D'
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/language.dart';
import 'chat_bank_test.dart' show newChat;

void main() => test('hỏi', () async {
      final env = Platform.environment;
      AppLanguage.useEnglish(env['ASK_EN'] == '1');
      final out = StringBuffer();
      for (final q in File(env['ASK_IN']!).readAsLinesSync().where((l) => l.trim().isNotEmpty)) {
        final r = await newChat().getResponse(q);
        out.writeln('# $q\n  [${r.route}] ${r.text.replaceAll('\n', ' / ')}');
      }
      File(env['ASK_OUT']!).writeAsStringSync(out.toString());
    });
D
en=0
if [ "${2:-}" = en ]; then en=1; fi
ASK_IN="$file" ASK_OUT="$out" ASK_EN=$en flutter test "$t" > "$log" 2>&1 || { tail -40 "$log"; exit 1; }
cat "$out"
