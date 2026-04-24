import 'package:flutter/foundation.dart';
import '../../domain/entities/story_entity.dart';
import '../../domain/usecases/fetch_thread_usecase.dart';

enum ThreadStatus { idle, loading, success, error }

class ThreadProvider extends ChangeNotifier {
  final FetchThreadUseCase _fetchThreadUseCase;

  ThreadProvider(this._fetchThreadUseCase);

  ThreadStatus _status = ThreadStatus.idle;
  StoryEntity? _story;
  String? _errorMessage;
  int _currentStoryId = 32540883;

  final Set<int> _collapsedCommentIds = {};
  ThreadStatus get status => _status;
  StoryEntity? get story => _story;
  String? get errorMessage => _errorMessage;
  int get currentStoryId => _currentStoryId;

  bool isCollapsed(int commentId) => _collapsedCommentIds.contains(commentId);

  Future<void> fetchThread(int storyId) async {
    _status = ThreadStatus.loading;
    _errorMessage = null;
    _currentStoryId = storyId;
    _collapsedCommentIds.clear();
    notifyListeners();
    try {
      _story = await _fetchThreadUseCase.execute(storyId);
      _status = ThreadStatus.success;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _status = ThreadStatus.error;
    }
    notifyListeners();
  }

  void toggleCollapse(int commentId) {
    if (_collapsedCommentIds.contains(commentId)) {
      _collapsedCommentIds.remove(commentId);
    } else {
      _collapsedCommentIds.add(commentId);
    }
    notifyListeners();
  }

  void expandAll() {
    _collapsedCommentIds.clear();
    notifyListeners();
  }

  void collapseAll() {
    if (_story != null) {
      for (final comment in _story!.comments) {
        _collapsedCommentIds.add(comment.id);
      }
      notifyListeners();
    }
  }
}
