import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MyDataConnectScreen extends StatefulWidget {
  final String userId;

  const MyDataConnectScreen({
    super.key,
    required this.userId,
  });

  @override
  State<MyDataConnectScreen> createState() => _MyDataConnectScreenState();
}

class _MyDataConnectScreenState extends State<MyDataConnectScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedBank = '신한은행';
  String _selectedAccountType = '입출금통장';
  bool _isConnecting = false;
  Map<String, dynamic>? _benefits;

  final List<String> _banks = [
    '신한은행',
    'KB국민은행',
    '우리은행',
    '하나은행',
    'NH농협은행',
    'IBK기업은행',
    '새마을금고',
    '신협',
  ];

  final List<String> _accountTypes = [
    '입출금통장',
    '저축예금',
    '정기예금',
    '정기적금',
    '투자상품',
  ];

  @override
  void initState() {
    super.initState();
    _loadBenefits();
  }

  Future<void> _loadBenefits() async {
    try {
      final benefits = await ApiService.getMyDataBenefits();
      setState(() {
        _benefits = benefits;
      });
    } catch (e) {
      // 혜택 정보 로드 실패 시 기본값 사용
    }
  }

  Future<void> _connectMyData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isConnecting = true;
    });

    try {
      // 마이데이터 연결
      await ApiService.connectMyData(
        userId: widget.userId,
        bankName: _selectedBank,
        accountType: _selectedAccountType,
      );

      // 마이데이터 동기화
      await ApiService.syncMyData(
        userId: widget.userId,
        bankName: _selectedBank,
        accountType: _selectedAccountType,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('마이데이터 연결이 완료되었습니다!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('연결 실패: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('마이데이터 연결'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 혜택 정보 카드
            if (_benefits != null) ...[
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.blue[600]),
                          const SizedBox(width: 8),
                          Text(
                            '마이데이터 연결 혜택',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...(_benefits!['benefits'] as List).map((benefit) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green, size: 16),
                            const SizedBox(width: 8),
                            Expanded(child: Text(benefit)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // 연결 폼
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '은행 계좌 연결',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // 은행 선택
                      DropdownButtonFormField<String>(
                        value: _selectedBank,
                        decoration: const InputDecoration(
                          labelText: '은행 선택',
                          border: OutlineInputBorder(),
                        ),
                        items: _banks.map((bank) {
                          return DropdownMenuItem(
                            value: bank,
                            child: Text(bank),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedBank = value!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '은행을 선택해주세요';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // 계좌 유형 선택
                      DropdownButtonFormField<String>(
                        value: _selectedAccountType,
                        decoration: const InputDecoration(
                          labelText: '계좌 유형',
                          border: OutlineInputBorder(),
                        ),
                        items: _accountTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedAccountType = value!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '계좌 유형을 선택해주세요';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // 연결 버튼
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isConnecting ? null : _connectMyData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[600],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isConnecting
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text('연결 중...'),
                                  ],
                                )
                              : const Text(
                                  '마이데이터 연결하기',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 보안 정보
            Card(
              color: Colors.grey[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.security, color: Colors.green[600]),
                        const SizedBox(width: 8),
                        Text(
                          '보안 안내',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• 모든 데이터는 암호화되어 안전하게 보관됩니다\n'
                      '• 본인 인증을 통해 안전하게 연결됩니다\n'
                      '• 언제든지 연결을 해제할 수 있습니다\n'
                      '• 개인정보는 상담 목적으로만 사용됩니다',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 