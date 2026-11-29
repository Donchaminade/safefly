import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Web builds: tells the recorder the first frame is on screen.
void markReady() => globalContext.setProperty('sfReady'.toJS, true.toJS);
