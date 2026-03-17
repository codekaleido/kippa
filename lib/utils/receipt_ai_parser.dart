class ReceiptAIParser {

  static Map<String, String> parse(String text) {

    String name = "";
    String date = "";
    String amount = "";

    List<String> lines = text.split("\n");

    /// BILL NAME (first big text usually)
    if (lines.isNotEmpty) {
      name = lines.first.trim();
    }

    /// DATE DETECTION
    RegExp dateRegex =
        RegExp(r'(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})');

    var dateMatch = dateRegex.firstMatch(text);

    if (dateMatch != null) {
      date = dateMatch.group(0)!;
    }

    /// AMOUNT DETECTION
    RegExp amountRegex =
        RegExp(r'₹?\s?\d+(\.\d{1,2})?');

    var matches = amountRegex.allMatches(text);

    if (matches.isNotEmpty) {
      amount = matches.last.group(0)!;
    }

    return {
      "name": name,
      "date": date,
      "amount": amount
    };
  }
}