import 'dart:js_interop';

@JS('window.takeNutriFlowRecovery')
external JSFunction? get _take;

String? takeRecovery() => (_take?.callAsFunction() as JSString?)?.toDart;
