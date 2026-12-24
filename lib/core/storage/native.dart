import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

Future<Database> openCookbook() async {
  final folder = await getApplicationSupportDirectory();
  return databaseFactoryIo.openDatabase('${folder.path}/nutriflow.db');
}
