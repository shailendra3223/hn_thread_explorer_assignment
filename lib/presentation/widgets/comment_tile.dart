import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/comment_entity.dart';
import '../providers/thread_provider.dart';

const List<Color> _depthColors = [
  Color(0xFFFF6600),
  Color(0xFF4A90E2),
  Color(0xFF7ED321),
  Color(0xFFBD10E0),
  Color(0xFF50E3C2),
  Color(0xFFF5A623),
];

Color _colorForDepth(int depth) =>
    _depthColors[depth % _depthColors.length];

class CommentTile extends StatelessWidget {
  final CommentEntity comment;
  final int depth;

  const CommentTile({
    super.key,
    required this.comment,
    required this.depth,
  });

  @override
  Widget build(BuildContext context) {
    if (!comment.isVisible) {
      return _DeletedCommentPlaceholder(depth: depth);
    }
    final provider = context.watch<ThreadProvider>();
    final isCollapsed = provider.isCollapsed(comment.id);
    final indentColor = _colorForDepth(depth);
    final indentWidth = depth * 12.0;

    return Padding(
      padding: EdgeInsets.only(left: indentWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3,
                  color: indentColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => provider.toggleCollapse(comment.id),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  border: Border.all(color: indentColor),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Center(
                                  child: Text(
                                    isCollapsed ? '+' : '−',
                                    style: TextStyle(
                                      color: indentColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              // Author
                              Text(
                                comment.author ?? 'anonymous',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: indentColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Time
                              if (comment.createdAt != null)
                                Text(
                                  timeago.format(comment.createdAt!),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              // Collapsed children count
                              if (isCollapsed &&
                                  comment.children.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Text(
                                  '(${comment.totalDescendants} children)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      if (!isCollapsed) ...[
                        if (comment.text != null)
                          _CommentBody(htmlText: comment.text!),
                        const SizedBox(height: 4),
                        ...comment.children.map(
                          (child) => CommentTile(
                            comment: child,
                            depth: depth + 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Colors.grey.shade200,
            indent: 0,
          ),
        ],
      ),
    );
  }
}

class _CommentBody extends StatelessWidget {
  final String htmlText;

  const _CommentBody({required this.htmlText});
  @override
  Widget build(BuildContext context) {
    return Html(
      data: htmlText,
      style: {
        'body': Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          fontSize: FontSize(14),
          color: Colors.grey.shade800,
          lineHeight: const LineHeight(1.5),
        ),
        'a': Style(
          color: const Color(0xFFFF6600),
          textDecoration: TextDecoration.underline,
        ),
        'code': Style(
          backgroundColor: const Color(0xFFF5F5F5),
          fontFamily: 'monospace',
          fontSize: FontSize(13),
          padding: HtmlPaddings.symmetric(horizontal: 4, vertical: 2),
        ),
        'pre': Style(
          backgroundColor: const Color(0xFF1E1E1E),
          color: const Color(0xFFD4D4D4),
          padding: HtmlPaddings.all(12),
          margin: Margins.symmetric(vertical: 8),
          fontFamily: 'monospace',
          fontSize: FontSize(12),
        ),
        'blockquote': Style(
          border: const Border(
            left: BorderSide(color: Color(0xFFFF6600), width: 3),
          ),
          padding: HtmlPaddings.only(left: 12),
          color: Colors.grey,
        ),
      },
      onLinkTap: (url, _, __) async {
        if (url == null) return;
        final uri = Uri.tryParse(url);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
  }
}

class _DeletedCommentPlaceholder extends StatelessWidget {
  final int depth;

  const _DeletedCommentPlaceholder({required this.depth});
  @override
  Widget build(BuildContext context) {
    final indentWidth = depth * 12.0;
    return Padding(
      padding: EdgeInsets.only(left: indentWidth),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.do_not_disturb_alt,
                size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 6),
            Text(
              '[deleted]',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontStyle: FontStyle.italic,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
