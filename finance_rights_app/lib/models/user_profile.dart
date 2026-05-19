import 'package:json_annotation/json_annotation.dart';

part 'user_profile.g.dart';

@JsonSerializable()
class UserProfile {
  final String userId;
  final String? name;
  final String? email;
  final String? phone;
  final Map<String, dynamic>? preferences;
  final List<MyDataConnection>? myDataConnections;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.userId,
    this.name,
    this.email,
    this.phone,
    this.preferences,
    this.myDataConnections,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);
  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}

@JsonSerializable()
class MyDataConnection {
  final String? id;
  final String userId;
  final String bankName;
  final String accountType;
  final String status;
  final double? balance;
  final List<Map<String, dynamic>>? transactionHistory;
  final DateTime connectedAt;
  final DateTime? lastSyncAt;

  MyDataConnection({
    this.id,
    required this.userId,
    required this.bankName,
    required this.accountType,
    required this.status,
    this.balance,
    this.transactionHistory,
    required this.connectedAt,
    this.lastSyncAt,
  });

  factory MyDataConnection.fromJson(Map<String, dynamic> json) {
    return MyDataConnection(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      bankName: json['bank_name'] as String,
      accountType: json['account_type'] as String,
      status: json['status'] as String,
      balance: json['balance'] as double?,
      transactionHistory: json['transaction_history'] != null 
          ? List<Map<String, dynamic>>.from(json['transaction_history'])
          : null,
      connectedAt: DateTime.parse(json['connected_at'] as String),
      lastSyncAt: json['last_sync'] != null 
          ? DateTime.parse(json['last_sync'] as String)
          : null,
    );
  }
  
  Map<String, dynamic> toJson() => _$MyDataConnectionToJson(this);
} 