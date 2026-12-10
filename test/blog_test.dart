import 'package:flutter_test/flutter_test.dart';
import 'package:wosafe/blog/blog_posts.dart';

void main() {
  test('blog posts are complete', () {
    expect(blogPosts.length, greaterThanOrEqualTo(20));
    expect(blogPosts.map((p) => p.id).toSet().length, blogPosts.length);
    for (final p in blogPosts) {
      expect(p.category.trim(), isNotEmpty, reason: p.id);
      expect(blogCategories.containsKey(p.category), isTrue, reason: p.id);
      expect(p.words, greaterThanOrEqualTo(250), reason: p.id);
    }
  });
}
