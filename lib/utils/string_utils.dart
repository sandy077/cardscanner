class StringUtils {
  static String formatCardNumber(String cardNumber) {
    // Remove all non-digit characters first
    final digits = cardNumber.replaceAll(RegExp(r'[^0-9]'), '');
    
    // Format with spaces every 4 digits
    return digits.replaceAllMapped(
      RegExp(r'(\d{4})(?=\d)'),
      (match) => '${match.group(0)} ',
    ).trim();
  }

  static String formatExpiryDate(String date) {
    final parts = date.split(RegExp(r'[\/\-]'));
    if (parts.length != 2) {
      return date;
    }

    String month = parts[0];
    String year = parts[1];

    if (year.length == 4) {
      year = year.substring(2);
    }

    return "$month/$year";
  }
}
