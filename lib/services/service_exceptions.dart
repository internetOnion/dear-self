sealed class ServiceException implements Exception {
  final String message;

  const ServiceException(this.message);

  @override
  String toString() => message;
}

enum ValidationRule {
  contentEmpty,
  titleTooLong,
  tooManyPhotos,
  nameEmpty,
  nameTooLong,
}

class ValidationException extends ServiceException {
  final ValidationRule rule;

  ValidationException(this.rule) : super('Validation failed: ${rule.name}');
}

class NotFoundException extends ServiceException {
  const NotFoundException(super.message);
}

class ConflictException extends ServiceException {
  const ConflictException(super.message);
}
