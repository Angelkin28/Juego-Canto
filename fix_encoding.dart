import 'dart:io';

void fixFile(String path) {
  final file = File(path);
  if (!file.existsSync()) return;
  var content = file.readAsStringSync(encoding: systemEncoding);
  // Reemplazos de UTF-8 corrompido
  final map = {
    'Ã³': 'ó', 'Ã­': 'í', 'Ã¡': 'á', 'Ã©': 'é', 'Ãº': 'ú',
    'Ã±': 'ñ', 'Ã': 'í', 'Â¿': '¿', 'Â¡': '¡',
    'ðŸŒ²': '??', 'ðŸ—ºï¸ ': '???', 'ðŸŒ¿': '??', 'âš”ï¸ ': '??',
    'ðŸ”¥': '??', 'âš™ï¸ ': '??', 'ðŸ ›ï¸ ': '???', 'âš—ï¸ ': '??',
    'ðŸ‘¿': '??', 'ðŸ’€': '??', 'ðŸ“–': '??'
  };
  map.forEach((k, v) {
    content = content.replaceAll(k, v);
  });
  file.writeAsStringSync(content);
}

void main() {
  fixFile('lib/screens/screen_story.dart');
  fixFile('lib/screens/screen_story_viewer.dart');
  print('Done fixing strings!');
}
