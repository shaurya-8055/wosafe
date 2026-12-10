import 'package:flutter/material.dart';

import '../theme.dart';
import 'blog_posts.dart';

export 'blog_posts.dart';

void _open(BuildContext context, BlogPost post) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => BlogPostScreen(post: post)),
);

/// All posts, filterable by category.
class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  String? _category; // null = All

  @override
  Widget build(BuildContext context) {
    final posts = _category == null
        ? blogPosts
        : blogPosts.where((p) => p.category == _category).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Articles')),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              children: [
                _chip('All', null),
                for (final c in blogCategories.keys) _chip(c, c),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: posts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final p = posts[i];
                return Tile(
                  color: p.tint,
                  onTap: () => _open(context, p),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.category} · ${p.minutes} min read',
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(p.title, style: W.display(19)),
                      const SizedBox(height: 6),
                      Text(
                        p.summary,
                        style: const TextStyle(
                          color: W.inkSoft,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String? value) {
    final selected = _category == value;
    final tint = value == null ? W.lavender : blogCategories[value]!.$1;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _category = value),
        backgroundColor: W.canvas,
        selectedColor: tint,
        side: BorderSide(color: selected ? tint : W.line),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          color: W.ink,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}

/// Reading view for one post.
class BlogPostScreen extends StatelessWidget {
  final BlogPost post;
  const BlogPostScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 17, height: 1.6, color: W.ink);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 40),
          children: [
            Text(
              '${post.category} · ${post.minutes} min read',
              style: const TextStyle(color: W.inkSoft, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Text(post.title, style: W.display(28)),
            const SizedBox(height: 20),
            for (final block in post.body.trim().split(RegExp(r'\n\s*\n')))
              _block(block.trim(), body),
          ],
        ),
      ),
    );
  }

  /// "## " = subheading, "- " lines = bullets, anything else = paragraph.
  Widget _block(String block, TextStyle body) {
    if (block.startsWith('## ')) {
      return Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 10),
        child: Text(block.substring(3), style: W.display(20)),
      );
    }
    final lines = block.split('\n');
    if (lines.every((l) => l.startsWith('- '))) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 11, right: 12),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: post.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Expanded(child: Text(l.substring(2), style: body)),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(lines.join(' '), style: body),
    );
  }
}

/// Horizontal strip: the first post of each category (6 cards).
/// No title row: the host adds one.
class BlogPreview extends StatelessWidget {
  const BlogPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final posts = [
      for (final c in blogCategories.keys)
        blogPosts.firstWhere((p) => p.category == c),
    ];
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: posts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = posts[i];
          return SizedBox(
            width: 230,
            child: Tile(
              color: p.tint,
              onTap: () => _open(context, p),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.category,
                    style: TextStyle(
                      color: p.accent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.title,
                    style: W.display(18),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Text(
                    '${p.minutes} min read',
                    style: const TextStyle(color: W.inkSoft, fontSize: 13),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
