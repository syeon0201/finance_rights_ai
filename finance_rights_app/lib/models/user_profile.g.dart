// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => UserProfile(
  userId: json['userId'] as String,
  name: json['name'] as String?,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  preferences: json['preferences'] as Map<String, dynamic>?,
  myDataConnections: (json['myDataConnections'] as List<dynamic>?)
      ?.map((e) => MyDataConnection.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'preferences': instance.preferences,
      'myDataConnections': instance.myDataConnections,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

MyDataConnection _$MyDataConnectionFromJson(Map<String, dynamic> json) =>
    MyDataConnection(
      id: json['id'] as String?,
      userId: json['userId'] as String,
      bankName: json['bankName'] as String,
      accountType: json['accountType'] as String,
      status: json['status'] as String,
      balance: (json['balance'] as num?)?.toDouble(),
      transactionHistory: (json['transactionHistory'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      connectedAt: DateTime.parse(json['connectedAt'] as String),
      lastSyncAt: json['lastSyncAt'] == null
          ? null
          : DateTime.parse(json['lastSyncAt'] as String),
    );

Map<String, dynamic> _$MyDataConnectionToJson(MyDataConnection instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'bankName': instance.bankName,
      'accountType': instance.accountType,
      'status': instance.status,
      'balance': instance.balance,
      'transactionHistory': instance.transactionHistory,
      'connectedAt': instance.connectedAt.toIso8601String(),
      'lastSyncAt': instance.lastSyncAt?.toIso8601String(),
    };
