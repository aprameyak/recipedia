import 'package:flutter_test/flutter_test.dart';
import 'package:recipedia/pages/post.dart';

void main() {
  test('title must not be blank', () {
    expect(validateTitle(null), isNotNull);
    expect(validateTitle('   '), isNotNull);
    expect(validateTitle('Dal'), isNull);
  });

  test('image URLs must be http or https', () {
    expect(validateImageUrl('', required: true), isNotNull);
    expect(validateImageUrl(''), isNull);
    expect(validateImageUrl('photo.jpg'), isNotNull);
    expect(validateImageUrl('ftp://example.com/a.jpg'), isNotNull);
    expect(validateImageUrl(' https://example.com/a.jpg '), isNull);
  });
}
