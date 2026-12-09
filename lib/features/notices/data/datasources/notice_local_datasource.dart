import 'package:notice101/core/storage/local_storage_service.dart';

abstract interface class NoticeLocalDataSource {
  Map<String, bool> readStates();

  Future<void> persistSnapshot(Map<String, bool> states);

  Future<void> persistReadState(String noticeId, {required bool isRead});

  Future<void> markAllRead();
}

class SharedPreferencesNoticeLocalDataSource implements NoticeLocalDataSource {
  SharedPreferencesNoticeLocalDataSource(this._storage);

  final LocalStorageService _storage;

  @override
  Map<String, bool> readStates() => _storage.readStates;

  @override
  Future<void> persistSnapshot(Map<String, bool> states) =>
      _storage.saveReadStates(states);

  @override
  Future<void> persistReadState(String noticeId, {required bool isRead}) =>
      _storage.setNoticeRead(noticeId, isRead: isRead);

  @override
  Future<void> markAllRead() => _storage.markAllRead();
}
