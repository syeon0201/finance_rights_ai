import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_profile.dart';

class ApiService {
  // 브라우저가 열린 호스트(예: localhost:8080)를 기준으로, API는 8000 포트로 호출
static String get baseUrl {
  final base = Uri.base; // 예: http://localhost:8080
  return Uri(
    scheme: base.scheme.isEmpty ? 'http' : base.scheme,
    host: base.host.isEmpty ? 'localhost' : base.host,
    port: 8000,
    path: 'api/v1', // 끝에 슬래시 넣지 말 것
  ).toString();
}

// 챗봇 질문
static Future<Map<String, dynamic>> queryChatbot({
  required String query,
  String? userId,
  bool includeMyData = false,
}) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/query'), // 올바른 엔드포인트
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'query': query,                 // 백엔드에서 기대하는 키에 맞춰 수정
        'user_id': userId,
        'include_mydata': includeMyData,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to query chatbot: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Network error: $e');
  }
}

  // 사용자 프로필 생성/업데이트
  static Future<UserProfile> updateUserProfile({
    required String userId,
    required Map<String, dynamic> profileData,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/$userId/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(profileData),
      );

      if (response.statusCode == 200) {
        return UserProfile.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 사용자 프로필 조회
  static Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$userId/profile'),
      );

      if (response.statusCode == 200) {
        return UserProfile.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to get profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 마이데이터 연결
  static Future<MyDataConnection> connectMyData({
    required String userId,
    required String bankName,
    required String accountType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/$userId/mydata/connect'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'bank_name': bankName,
          'account_type': accountType,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('API Response: $responseData'); // 디버깅용 로그
        return MyDataConnection.fromJson(responseData);
      } else {
        throw Exception('Failed to connect mydata: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in connectMyData: $e'); // 디버깅용 로그
      throw Exception('Network error: $e');
    }
  }

  // 마이데이터 동기화
  static Future<Map<String, dynamic>> syncMyData({
    required String userId,
    required String bankName,
    required String accountType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/$userId/mydata/sync'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'bank_name': bankName,
          'account_type': accountType,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to sync mydata: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 재무 분석
  static Future<Map<String, dynamic>> getFinancialAnalysis(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$userId/analysis'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get analysis: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 마이데이터 혜택 정보
  static Future<Map<String, dynamic>> getMyDataBenefits() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/mydata/benefits'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get benefits: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
} 