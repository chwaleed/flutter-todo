/// Validation service for task creation and editing
/// 
/// Provides validation methods that return ValidationResult objects
/// containing validation status and error messages.
class ValidationService {
  /// Validates a task title
  /// 
  /// Rules:
  /// - Title must not be null or empty
  /// - Title must not be only whitespace
  /// - Title must not exceed 200 characters
  static ValidationResult validateTaskTitle(String? title) {
    if (title == null || title.isEmpty) {
      return ValidationResult.invalid('Task title is required');
    }
    
    if (title.trim().isEmpty) {
      return ValidationResult.invalid('Task title cannot be only whitespace');
    }
    
    if (title.length > 200) {
      return ValidationResult.invalid('Task title cannot exceed 200 characters');
    }
    
    return ValidationResult.valid();
  }

  /// Validates a task description
  /// 
  /// Rules:
  /// - Description is optional (can be null or empty)
  /// - If provided, no length restrictions (multi-line allowed)
  static ValidationResult validateTaskDescription(String? description) {
    // Description is optional, so null or empty is valid
    return ValidationResult.valid();
  }

  /// Validates a due date
  /// 
  /// Rules:
  /// - Due date is optional (can be null)
  /// - If provided, must be a valid DateTime
  /// - No restriction on past dates (user can set past dates if needed)
  static ValidationResult validateDueDate(DateTime? dueDate) {
    // Due date is optional, so null is valid
    // If provided, DateTime type ensures it's valid
    return ValidationResult.valid();
  }

  /// Validates complete task creation data
  /// 
  /// Validates all fields required for task creation:
  /// - Title (required, non-empty, max 200 chars)
  /// - Description (optional)
  /// - Due date (optional)
  /// 
  /// Returns the first validation error encountered, or valid if all pass
  static ValidationResult validateTaskCreation({
    required String? title,
    String? description,
    DateTime? dueDate,
  }) {
    // Validate title (most critical field)
    final titleResult = validateTaskTitle(title);
    if (!titleResult.isValid) {
      return titleResult;
    }
    
    // Validate description
    final descriptionResult = validateTaskDescription(description);
    if (!descriptionResult.isValid) {
      return descriptionResult;
    }
    
    // Validate due date
    final dueDateResult = validateDueDate(dueDate);
    if (!dueDateResult.isValid) {
      return dueDateResult;
    }
    
    // All validations passed
    return ValidationResult.valid();
  }
}

/// Result of a validation operation
/// 
/// Contains validation status and optional error message
class ValidationResult {
  /// Whether the validation passed
  final bool isValid;
  
  /// Error message if validation failed, null otherwise
  final String? errorMessage;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  /// Creates a valid validation result
  factory ValidationResult.valid() => const ValidationResult(isValid: true);
  
  /// Creates an invalid validation result with an error message
  factory ValidationResult.invalid(String message) =>
      ValidationResult(isValid: false, errorMessage: message);
}
