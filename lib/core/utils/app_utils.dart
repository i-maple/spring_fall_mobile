import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:intl/intl.dart';

/// Utility functions used throughout the application.
///
/// This class contains static helper methods for common operations
/// like validation, formatting, and data manipulation.
class AppUtils {
  // Private constructor to prevent instantiation
  AppUtils._();

  /// Validates email format using RegExp.
  ///
  /// Returns true if [email] has valid email format, false otherwise.
  static bool isValidEmail(String email) {
    if (email.isEmpty) return false;

    final RegExp emailRegExp = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegExp.hasMatch(email);
  }

  /// Validates password strength.
  ///
  /// Returns true if [password] meets minimum requirements:
  /// - At least 8 characters long
  /// - Contains at least one uppercase letter
  /// - Contains at least one lowercase letter
  /// - Contains at least one number
  /// - Contains at least one special character
  static bool isValidPassword(String password) {
    if (password.length < 8) return false;

    final bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    final bool hasNumbers = password.contains(RegExp(r'[0-9]'));
    final bool hasSpecialCharacters = password.contains(
      RegExp(r'[!@#$%^&*(),.?":{}|<>]'),
    );

    return hasUppercase && hasLowercase && hasNumbers && hasSpecialCharacters;
  }

  /// Validates phone number format.
  ///
  /// Returns true if [phoneNumber] has valid format (digits and common symbols).
  static bool isValidPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return false;

    final RegExp phoneRegExp = RegExp(r'^[\+]?[0-9\-\(\)\s]+$');
    return phoneRegExp.hasMatch(phoneNumber) && phoneNumber.length >= 10;
  }

  /// Formats currency amount with proper decimal places and symbol.
  ///
  /// [amount] - The monetary amount to format
  /// [currencySymbol] - The currency symbol (default: '\$')
  /// [decimalPlaces] - Number of decimal places (default: 2)
  static String formatCurrency(
    double amount, {
    String currencySymbol = '\$',
    int decimalPlaces = 2,
  }) {
    final NumberFormat formatter = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: decimalPlaces,
    );
    return formatter.format(amount);
  }

  /// Formats date to readable string.
  ///
  /// [dateTime] - The date to format
  /// [format] - The format pattern (default: 'MMM dd, yyyy')
  static String formatDate(
    DateTime dateTime, {
    String format = 'MMM dd, yyyy',
  }) {
    final DateFormat formatter = DateFormat(format);
    return formatter.format(dateTime);
  }

  /// Formats time to readable string.
  ///
  /// [dateTime] - The time to format
  /// [use24Hour] - Whether to use 24-hour format (default: false)
  static String formatTime(DateTime dateTime, {bool use24Hour = false}) {
    final String format = use24Hour ? 'HH:mm' : 'hh:mm a';
    final DateFormat formatter = DateFormat(format);
    return formatter.format(dateTime);
  }

  /// Gets time ago string (e.g., "2 hours ago", "3 days ago").
  ///
  /// [dateTime] - The past date to compare with now
  static String getTimeAgo(DateTime dateTime) {
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return formatDate(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  /// Generates a random string of specified length.
  ///
  /// [length] - The length of the generated string
  /// [includeNumbers] - Whether to include numbers (default: true)
  /// [includeSymbols] - Whether to include symbols (default: false)
  static String generateRandomString(
    int length, {
    bool includeNumbers = true,
    bool includeSymbols = false,
  }) {
    String chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

    if (includeNumbers) {
      chars += '0123456789';
    }

    if (includeSymbols) {
      chars += '!@#\$%^&*()_+-=[]{}|;:,.<>?';
    }

    final Random random = Random();
    final List<String> result = List<String>.generate(
      length,
      (int index) => chars[random.nextInt(chars.length)],
    );

    return result.join();
  }

  /// Capitalizes the first letter of each word in a string.
  ///
  /// [input] - The string to capitalize
  static String capitalizeWords(String input) {
    if (input.isEmpty) return input;

    return input
        .split(' ')
        .map(
          (String word) => word.isEmpty
              ? word
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  /// Truncates string if it exceeds maximum length.
  ///
  /// [text] - The text to truncate
  /// [maxLength] - Maximum allowed length
  /// [suffix] - Suffix to add when truncated (default: '...')
  static String truncateText(
    String text,
    int maxLength, {
    String suffix = '...',
  }) {
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength - suffix.length) + suffix;
  }

  /// Converts bytes to human readable format.
  ///
  /// [bytes] - Number of bytes
  /// [decimals] - Number of decimal places (default: 1)
  static String formatBytes(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return '0 B';

    const List<String> suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final int i = (log(bytes) / log(1024)).floor();
    final double size = bytes / pow(1024, i);

    return '${size.toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  /// Debounces function calls to prevent excessive executions.
  ///
  /// [func] - The function to debounce
  /// [delay] - Delay duration
  static Timer? _debounceTimer;
  static void debounce(void Function() func, Duration delay) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, func);
  }

  /// Safely parses JSON string with error handling.
  ///
  /// [jsonString] - The JSON string to parse
  /// Returns parsed object or null if parsing fails
  static dynamic safeJsonDecode(String jsonString) {
    try {
      return json.decode(jsonString);
    } catch (e) {
      return null;
    }
  }

  /// Safely encodes object to JSON string.
  ///
  /// [object] - The object to encode
  /// Returns JSON string or null if encoding fails
  static String? safeJsonEncode(dynamic object) {
    try {
      return json.encode(object);
    } catch (e) {
      return null;
    }
  }

  /// Checks if app is running in debug mode.
  static bool get isDebugMode {
    bool debugMode = false;
    assert(() {
      debugMode = true;
      return true;
    }());
    return debugMode;
  }

  /// Creates a delay for the specified duration.
  ///
  /// Useful for adding artificial delays or implementing retry logic.
  static Future<void> delay(Duration duration) {
    return Future<void>.delayed(duration);
  }

  /// Removes all whitespace from a string.
  ///
  /// [input] - The string to process
  static String removeWhitespace(String input) {
    return input.replaceAll(RegExp(r'\s+'), '');
  }

  /// Checks if a string contains only numeric characters.
  ///
  /// [input] - The string to check
  static bool isNumeric(String input) {
    if (input.isEmpty) return false;
    return double.tryParse(input) != null;
  }

  /// Converts a string to kebab-case.
  ///
  /// [input] - The string to convert
  static String toKebabCase(String input) {
    return input
        .replaceAllMapped(
          RegExp(r'[A-Z]'),
          (Match match) => '-${match.group(0)!.toLowerCase()}',
        )
        .replaceAll(RegExp(r'[\s_]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  /// Converts a string to snake_case.
  ///
  /// [input] - The string to convert
  static String toSnakeCase(String input) {
    return input
        .replaceAllMapped(
          RegExp(r'[A-Z]'),
          (Match match) => '_${match.group(0)!.toLowerCase()}',
        )
        .replaceAll(RegExp(r'[\s-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
