// Stub file for non-web platforms
// This file provides empty implementations for html functions

class Blob {
  Blob(List<dynamic> data);
}

class Url {
  static String createObjectUrlFromBlob(Blob blob) => '';
  static void revokeObjectUrl(String url) {}
}

class AnchorElement {
  AnchorElement({String? href});
  void setAttribute(String name, String value) {}
  void click() {}
}

class File {
  File(List<dynamic> data, String name);
}

class Navigator {
  dynamic share(Map<String, dynamic> data) async {}
}

class Window {
  Navigator navigator = Navigator();
}

Window get window => Window();
