class BankDetails {
  int? id;
  String bankName;
  String sortCode;
  String accountNumber;
  String accountTitle; // Account title (account holder name)

  BankDetails({
    this.id,
    required this.bankName,
    required this.sortCode,
    required this.accountNumber,
    required this.accountTitle,
  });

  // Factory method to create an instance of the model from JSON
  factory BankDetails.fromJson(Map<String, dynamic> json) {
    return BankDetails(
      id: json['id'] as int?,
      bankName: json['bank_name'] as String? ?? '',
      sortCode: json['sort_code'] as String? ?? '',
      accountNumber: json['account_number'] as String? ?? '',
      accountTitle: json['account_title'] as String? ?? '',
    );
  }

  // Method to convert the model to JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'bank_name': bankName,
      'sort_code': sortCode,
      'account_number': accountNumber,
      'account_title': accountTitle,
    };
  }
}

