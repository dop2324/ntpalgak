import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('도움말'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '면책조항',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.0,
              ),
            ),
            SizedBox(height: 16.0),
            Text(
              '이 앱은 대한민국 정부나 그 어떤 정부 기관과도 공식적인 연관이 없습니다. 제공되는 모든 정보는 공개적으로 접근 가능한 출처에서 가져온 것이며, 정보의 정확성, 완전성, 최신성에 대해 보장하지 않습니다. 사용자는 제공된 정보를 자신의 책임 하에 사용해야 하며, 그로 인한 결과에 대해 앱 개발자는 책임을 지지 않습니다.',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
