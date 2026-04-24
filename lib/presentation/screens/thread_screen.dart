import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/thread_provider.dart';
import '../widgets/comment_tile.dart';
import '../widgets/story_header.dart';

class ThreadScreen extends StatefulWidget {
  const ThreadScreen({super.key});

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final TextEditingController _idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ThreadProvider>();
      _idController.text = provider.currentStoryId.toString();
      provider.fetchThread(provider.currentStoryId);
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _onFetch() {
    final id = int.tryParse(_idController.text.trim());
    if (id == null || id <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Story ID.')),
      );
      return;
    }
    context.read<ThreadProvider>().fetchThread(id);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _SearchBar(
            controller: _idController,
            onFetch: _onFetch,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFF6600),
      elevation: 0,
      title: const Row(
        children: [
          Icon(Icons.layers, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            'HN Thread Explorer',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: [
        Consumer<ThreadProvider>(
          builder: (context, provider, _) {
            if (provider.status != ThreadStatus.success) {
              return const SizedBox.shrink();
            }
            return PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) {
                if (value == 'expand') provider.expandAll();
                if (value == 'collapse') provider.collapseAll();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                    value: 'expand', child: Text('Expand All')),
                PopupMenuItem(
                    value: 'collapse', child: Text('Collapse All')),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<ThreadProvider>(
      builder: (context, provider, _) {
        switch (provider.status) {
          case ThreadStatus.idle:
            return const _IdleView();

          case ThreadStatus.loading:
            return const _LoadingView();

          case ThreadStatus.error:
            return _ErrorView(
              message: provider.errorMessage ?? 'Unknown error.',
              onRetry: () =>
                  provider.fetchThread(provider.currentStoryId),
            );

          case ThreadStatus.success:
            final story = provider.story!;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: StoryHeader(story: story),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final comment = story.comments[index];
                      return RepaintBoundary(
                        child: CommentTile(
                          key: ValueKey(comment.id),
                          comment: comment,
                          depth: 0,
                        ),
                      );
                    },
                    childCount: story.comments.length,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            );
        }
      },
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onFetch;

  const _SearchBar({required this.controller, required this.onFetch});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: const Color(0xFFF6F0E8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter Story ID (e.g. 166666)',
                hintStyle: TextStyle(
                    color: Colors.grey.shade500, fontSize: 13),
                prefixIcon: const Icon(Icons.tag,
                    color: Color(0xFFFF6600), size: 18),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                      color: Color(0xFFFF6600), width: 1.5),
                ),
              ),
              onSubmitted: (_) => onFetch(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onFetch,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6600),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Load',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Enter a Story ID to load the thread.',
        style: TextStyle(color: Colors.grey, fontSize: 14),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            valueColor:
                AlwaysStoppedAnimation<Color>(Color(0xFFFF6600)),
          ),
          SizedBox(height: 16),
          Text(
            'Fetching thread…',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent,
                  fontSize: 14),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh,
                  color: Color(0xFFFF6600)),
              label: const Text('Retry',
                  style: TextStyle(color: Color(0xFFFF6600))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFF6600)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
