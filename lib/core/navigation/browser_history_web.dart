import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Steps the browser back one entry, as its own back button does (#335).
bool platformHistoryBack() {
  globalContext
      .getProperty<JSObject>('history'.toJS)
      .callMethod<JSAny?>('back'.toJS);
  return true;
}

/// Reloads the page, which always recovers a crashed app (#428).
bool platformReload() {
  globalContext
      .getProperty<JSObject>('location'.toJS)
      .callMethod<JSAny?>('reload'.toJS);
  return true;
}
