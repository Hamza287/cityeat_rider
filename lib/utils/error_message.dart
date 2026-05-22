String? extractErrorMessage(dynamic error) {
  if (error == null) return null;
  if (error is String) return error;
  if (error is Iterable) {
    for (final item in error) {
      final message = extractErrorMessage(item);
      if (message != null && message.isNotEmpty) return message;
    }
    return null;
  }
  if (error is Map) {
    for (final key in const ['message', 'error']) {
      final message = extractErrorMessage(error[key]);
      if (message != null && message.isNotEmpty) return message;
    }

    for (final value in error.values) {
      final message = extractErrorMessage(value);
      if (message != null && message.isNotEmpty) return message;
    }
    return null;
  }

  return error.toString();
}
