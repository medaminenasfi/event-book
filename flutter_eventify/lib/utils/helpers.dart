String t(Map<String, Map<String, String>> strings, String locale, String key) {
  return strings[locale]?[key] ?? strings['en']?[key] ?? key;
}
