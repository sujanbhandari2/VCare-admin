class AccountSetupModel {
  const AccountSetupModel({this.message});

  final String? message;

  factory AccountSetupModel.fromJson(Map<String, dynamic> json) {
    return AccountSetupModel(
      message:
          json['message']?.toString() ??
          json['Message']?.toString() ??
          json['details']?.toString(),
    );
  }
}
