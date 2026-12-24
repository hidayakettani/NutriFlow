import 'package:sembast_web/sembast_web.dart';

Future<Database> openCookbook() => databaseFactoryWeb.openDatabase('nutriflow');
