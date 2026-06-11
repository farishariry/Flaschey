/// Exception terstandarisasi untuk error dari API.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  /// Pesan error pertama dari validasi Laravel (jika ada).
  String? get firstFieldError {
    if (errors == null || errors!.isEmpty) return null;
    final firstKey = errors!.keys.first;
    final messages = errors![firstKey];
    if (messages == null || messages.isEmpty) return null;
    return messages.first;
  }

  @override
  String toString() => message;
}
