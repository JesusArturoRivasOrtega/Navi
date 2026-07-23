class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Error de servidor']);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Sin conexión']);
}

class AuthException implements Exception {
  final String message;
  const AuthException([this.message = 'Error de autenticación']);
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = 'No encontrado']);
}

class StorageException implements Exception {
  final String message;
  const StorageException([this.message = 'Error de almacenamiento']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Error de caché']);
}
