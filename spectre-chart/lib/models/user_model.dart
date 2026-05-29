class User {
  final String id;
  final String email;
  final String username;
  final String password;
  bool isPremium;
  int premiumDaysRemaining;
  bool isIdentityVerified;
  String? walletAddress;
  String? phoneNumber;
  double demoBalance;
  DateTime? premiumStartDate;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.password,
    this.isPremium = false,
    this.premiumDaysRemaining = 0,
    this.isIdentityVerified = false,
    this.walletAddress,
    this.phoneNumber,
    this.demoBalance = 100000.0,
    this.premiumStartDate,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'username': username,
    'password': password,
    'isPremium': isPremium,
    'premiumDaysRemaining': premiumDaysRemaining,
    'isIdentityVerified': isIdentityVerified,
    'walletAddress': walletAddress,
    'phoneNumber': phoneNumber,
    'demoBalance': demoBalance,
    'premiumStartDate': premiumStartDate?.toIso8601String(),
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    email: json['email'],
    username: json['username'],
    password: json['password'],
    isPremium: json['isPremium'] ?? false,
    premiumDaysRemaining: json['premiumDaysRemaining'] ?? 0,
    isIdentityVerified: json['isIdentityVerified'] ?? false,
    walletAddress: json['walletAddress'],
    phoneNumber: json['phoneNumber'],
    demoBalance: (json['demoBalance'] ?? 100000).toDouble(),
    premiumStartDate: json['premiumStartDate'] != null 
        ? DateTime.parse(json['premiumStartDate']) 
        : null,
  );

  bool get canTradeDemo => demoBalance > 0;
}