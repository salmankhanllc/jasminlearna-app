import 'package:flutter_test/flutter_test.dart';
import 'package:jasminlearna_app/screens/lesson_detail.dart';

void main() {
  test('lesson HTML converts to readable blocks', () {
    final blocks = htmlToBlocks('<h2>Grammar</h2><p>Hello <strong>world</strong> &amp; friends.</p><ul><li>One</li><li>Two</li></ul>');
    expect(blocks.length, 4);
    expect(blocks[0].kind, BlockKind.h2);
    expect(blocks[1].text, 'Hello world & friends.');
    expect(blocks[2].kind, BlockKind.bullet);
    expect(blocks[3].text, 'Two');
  });

  test('empty lesson HTML gives no blocks', () {
    expect(htmlToBlocks('   '), isEmpty);
  });
}
