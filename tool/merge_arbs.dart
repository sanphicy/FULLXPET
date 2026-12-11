import 'dart:convert';
import 'dart:io';

void main() {
  final supportedLocales = ['en', 'zh'];
  final srcDir = Directory('lib/common/l10n/src');
  final targetDir = Directory('lib/common/l10n');

  if (!srcDir.existsSync()) {
    stderr.writeln('❌ 源文件夹不存在: ${srcDir.path}');
    exitCode = 1;
    return;
  }

  final pendingWrites = <File, String>{};
  final summaryLogs = <String>[];
  bool hasError = false;

  for (final locale in supportedLocales) {
    final mergedMap = <String, dynamic>{'@@locale': locale};

    final files =
        srcDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('_$locale.arb')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      try {
        final content = file.readAsStringSync();
        final decoded = jsonDecode(content);
        if (decoded is! Map<String, dynamic>) {
          stderr.writeln('❌ 文件根节点不是 JSON 对象: ${file.path}');
          hasError = true;
          continue;
        }

        decoded.remove('@@locale');

        for (final key in decoded.keys) {
          if (mergedMap.containsKey(key)) {
            print('⚠️ 警告: 发现重复的 Key [$key] 在文件 ${file.path} 中，将会被覆盖！');
          }
        }

        mergedMap.addAll(decoded);
      } catch (e) {
        stderr.writeln('❌ 解析文件失败 ${file.path}: $e');
        hasError = true;
      }
    }

    final targetFile = File('${targetDir.path}/app_$locale.arb');
    const encoder = JsonEncoder.withIndent('  ');
    pendingWrites[targetFile] = encoder.convert(mergedMap);
    summaryLogs.add('✅ 成功合并 $locale 语言包，共 ${mergedMap.length - 1} 个条目 -> ${targetFile.path}');
  }

  // 只要任一源文件解析失败，直接中止并保留原 app_*.arb 不被破坏
  if (hasError) {
    stderr.writeln('❌ 存在解析失败的源文件，已中止写入，未覆盖原有 app_*.arb');
    exitCode = 1;
    return;
  }

  pendingWrites.forEach((file, content) {
    file.writeAsStringSync(content);
  });
  for (final log in summaryLogs) {
    print(log);
  }
}
