import 'package:flutter/material.dart';
import 'screens/chat_screen.dart';
import 'screens/mydata_connect_screen.dart';

void main() {
  runApp(const FinanceRightsApp());
}

class FinanceRightsApp extends StatelessWidget {
  const FinanceRightsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '금융권리보호 AI',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        '/chat': (context) => const ChatScreen(),
        '/mydata-connect': (context) => const MyDataConnectScreen(userId: 'demo_user'),
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasMyData = false;
  final String _userId = 'demo_user';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('금융권리보호 AI'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_hasMyData ? Icons.link : Icons.link_off),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyDataConnectScreen(userId: _userId),
                ),
              );
              if (result == true) {
                setState(() {
                  _hasMyData = true;
                });
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더 섹션
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.smart_toy, size: 40, color: Colors.blue[600]),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '금융권리보호 AI 상담사',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[600],
                                ),
                              ),
                              const Text(
                                '24시간 언제든지 상담받으세요',
                                style: TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_hasMyData)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              '마이데이터가 연결되어 개인화된 상담을 제공합니다',
                              style: TextStyle(color: Colors.green),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info, color: Colors.orange),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '마이데이터를 연결하시면 더욱 정확한 상담을 받으실 수 있습니다',
                                style: TextStyle(color: Colors.orange),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 기능 카드들
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildFeatureCard(
                    icon: Icons.chat,
                    title: 'AI 상담',
                    description: '금융 관련 질문에 답변',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            userId: _userId,
                            hasMyData: _hasMyData,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    icon: Icons.link,
                    title: '마이데이터',
                    description: _hasMyData ? '연결됨' : '연결하기',
                    color: _hasMyData ? Colors.green : Colors.orange,
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MyDataConnectScreen(userId: _userId),
                        ),
                      );
                      if (result == true) {
                        setState(() {
                          _hasMyData = true;
                        });
                      }
                    },
                  ),
                  _buildFeatureCard(
                    icon: Icons.analytics,
                    title: '재무분석',
                    description: '자산 현황 분석',
                    color: Colors.purple,
                    onTap: () {
                      // 재무분석 화면으로 이동
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('재무분석 기능은 준비 중입니다')),
                      );
                    },
                  ),
                  _buildFeatureCard(
                    icon: Icons.help,
                    title: '도움말',
                    description: '사용법 안내',
                    color: Colors.teal,
                    onTap: () {
                      // 도움말 화면으로 이동
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('도움말 기능은 준비 중입니다')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
} 