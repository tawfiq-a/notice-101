import 'package:flutter/foundation.dart';

class DebugFailureFlags extends ChangeNotifier {
  DebugFailureFlags({
    bool initialFailNextGet = false,
    bool initialFailNextSave = false,
    bool initialReturnEmptyNotices = false,
  }) : _failNextGet = initialFailNextGet,
       _failNextSave = initialFailNextSave,
       _returnEmptyNotices = initialReturnEmptyNotices;

  bool _failNextGet;
  bool _failNextSave;
  bool _returnEmptyNotices;

  bool get failNextGet => _failNextGet;
  bool get failNextSave => _failNextSave;
  bool get returnEmptyNotices => _returnEmptyNotices;

  set failNextGet(bool value) {
    if (_failNextGet == value) return;
    _failNextGet = value;
    notifyListeners();
  }

  set failNextSave(bool value) {
    if (_failNextSave == value) return;
    _failNextSave = value;
    notifyListeners();
  }

  set returnEmptyNotices(bool value) {
    if (_returnEmptyNotices == value) return;
    _returnEmptyNotices = value;
    notifyListeners();
  }

  bool consumeGetFailure() {
    if (!_failNextGet) return false;
    _failNextGet = false;
    notifyListeners();
    return true;
  }

  bool consumeSaveFailure() {
    if (!_failNextSave) return false;
    _failNextSave = false;
    notifyListeners();
    return true;
  }

  void reset() {
    _failNextGet = false;
    _failNextSave = false;
    _returnEmptyNotices = false;
    notifyListeners();
  }
}
