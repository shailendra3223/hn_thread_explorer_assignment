import '../entities/story_entity.dart';
import '../../data/repositories/thread_repository.dart';

class FetchThreadUseCase {
  final ThreadRepository _repository;

  FetchThreadUseCase(this._repository);
  Future<StoryEntity> execute(int storyId) async {
    if (storyId <= 0) {
      throw ArgumentError('Story ID must be a positive integer.');
    }
    return _repository.fetchThread(storyId);
  }
}
