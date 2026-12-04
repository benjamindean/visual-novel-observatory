final _nonNameCharacters = RegExp(r'[^\p{L}\p{N}]', unicode: true);

const _placeholderNames = {
  'unknown',
  'unnamed',
  'nameless',
  'unidentified',
  'notavailable',
  'notspecified',
  '不明',
  '名無し',
};

bool hasNamedCharacter(String name) {
  final value = name.trim().toLowerCase();
  final normalized = value.replaceAll(_nonNameCharacters, '');

  return value != 'n/a' &&
      normalized.isNotEmpty &&
      !_placeholderNames.contains(normalized);
}
