/// Not on the web: there's no file to save.
Future<void> saveTextFile(String name, String text) async {}

/// Not on the web: no file picker (null = nothing chosen).
Future<String?> pickTextFile() async => null;
