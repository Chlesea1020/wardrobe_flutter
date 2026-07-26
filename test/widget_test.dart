import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WardrobeApp());
    await tester.pump();
    // 验证底部导航栏存在
    expect(find.text('衣橱'), findsWidgets);
    expect(find.text('搭配'), findsWidgets);
    expect(find.text('天气'), findsWidgets);
    expect(find.text('打卡'), findsWidgets);
  });
}
