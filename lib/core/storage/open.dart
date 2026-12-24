import 'package:sembast/sembast.dart';

import 'native.dart' if (dart.library.js_interop) 'browser.dart' as platform;

Future<Database> openCookbook() => platform.openCookbook();
