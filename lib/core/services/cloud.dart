import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class CloudError implements Exception {
  const CloudError(this.message);
  final String message;
}

class Cloud {
  // Public client configuration only. Authorization is enforced by Supabase RLS.
  Cloud({
    this.url = const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://fgppznwhpaqwejvrcgij.supabase.co',
    ),
    this.key = const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: 'sb_publishable_KAZ-3oRbSlhGjmpVbaAQsw_MdeVzrDX',
    ),
    http.Client? client,
  }) : client = client ?? http.Client();
  final String url, key;
  final http.Client client;
  bool get configured =>
      RegExp(r'^https://[a-z0-9]+\.supabase\.co$').hasMatch(url) &&
      key.startsWith('sb_publishable_');
  String? _token;
  String? _refresh;
  String owner = '';
  String email = '';
  final _photos = <String, String>{};
  static const conflict = CloudError(
    'Hay cambios en otro dispositivo. Conservamos ambas versiones por separado.',
  );
  static const expired = CloudError(
    'Volvé a iniciar sesión. Tus cambios quedan en este dispositivo.',
  );
  Future<http.Response> _request(
    String path, {
    Object? data,
    bool retry = true,
  }) async {
    if (!configured) throw const CloudError('Falta configurar Supabase.');
    final headers = {
      'apikey': key,
      if (_token != null) 'Authorization': 'Bearer $_token',
      'Content-Type': data is List<int>
          ? 'application/octet-stream'
          : 'application/json',
    };
    final uri = Uri.parse('$url/$path');
    final r =
        await (data == null
                ? client.get(uri, headers: headers)
                : client.post(
                    uri,
                    headers: headers,
                    body: data is List<int> ? data : jsonEncode(data),
                  ))
            .timeout(const Duration(seconds: 30));
    if (r.statusCode == 401 && retry && _refresh != null) {
      _token = null;
      final refresh = await _request(
        'auth/v1/token?grant_type=refresh_token',
        data: {'refresh_token': _refresh},
        retry: false,
      );
      _session(jsonDecode(refresh.body));
      return _request(path, data: data, retry: false);
    }
    if (r.statusCode >= 400) {
      if (r.body.contains('stale library revision')) throw conflict;
      if (r.statusCode == 401 || path.contains('refresh_token')) throw expired;
      if (r.statusCode == 429) {
        throw const CloudError('Demasiados intentos. Esperá un momento.');
      }
      if (path.startsWith('auth/')) {
        throw const CloudError(
          'Revisá el correo, la contraseña y la confirmación de tu cuenta.',
        );
      }
      if (r.statusCode == 409 && path.startsWith('storage/')) return r;
      throw const CloudError(
        'No se pudo sincronizar. Revisá la configuración o el tamaño de las fotos.',
      );
    }
    return r;
  }

  void _session(Map m) {
    final id = m['user']['id'] as String;
    if (owner.isNotEmpty && owner != id) throw expired;
    owner = id;
    email = m['user']['email'] as String;
    _token = m['access_token'];
    _refresh = m['refresh_token'];
  }

  Future<bool> login(
    String address,
    String password, {
    bool register = false,
  }) async {
    final r = await _request(
      register ? 'auth/v1/signup' : 'auth/v1/token?grant_type=password',
      data: {'email': address.trim(), 'password': password},
    );
    final m = jsonDecode(r.body);
    if (register && m['access_token'] == null) return false;
    _session(m);
    return true;
  }

  Future<void> logout() async {
    try {
      if (_token != null) {
        await _request('auth/v1/logout?scope=local', data: {}, retry: false);
      }
    } finally {
      _token = null;
      _refresh = null;
      _photos.clear();
      client.close();
    }
  }

  Iterable<Map> _images(Map m) sync* {
    yield* (m['recipes'] as List).cast<Map>();
    if (m['protein'] is Map) yield m['protein'];
  }

  Future<int> push(int revision, Map<String, dynamic> snapshot) async {
    final m = jsonDecode(jsonEncode(snapshot)) as Map;
    for (final item in _images(m)) {
      final photo = item.remove('photo') as String?;
      if (photo == null) continue;
      final bytes = base64Decode(photo);
      final name = sha256.convert(bytes).toString();
      if (!_photos.containsKey(name)) {
        await _request(
          'storage/v1/object/nutriflow-photos/$owner/$name',
          data: bytes,
        );
        _photos[name] = photo;
      }
      item['imageId'] = name;
    }
    return jsonDecode(
      (await _request(
        'rest/v1/rpc/save_nutriflow_library',
        data: {'expected_revision': revision, 'snapshot': m},
      )).body,
    ) as int;
  }

  Future<(int, Map<String, dynamic>?)> pull(int known) async {
    final rows = jsonDecode(
      utf8.decode(
        (await _request(
          'rest/v1/nutriflow_libraries?select=revision,payload&owner_id=eq.$owner',
        )).bodyBytes,
      ),
    ) as List;
    if (rows.isEmpty) return (0, null);
    final row = rows.single;
    final revision = row['revision'] as int;
    if (revision == known) return (known, null);
    final m = row['payload'] as Map<String, dynamic>;
    if (m['version'] != 1) {
      throw const CloudError('Actualizá NutriFlow para abrir esta versión.');
    }
    for (final item in _images(m)) {
      final id = item.remove('imageId') as String?;
      if (id == null) continue;
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(id)) {
        throw const FormatException();
      }
      if (!_photos.containsKey(id)) {
        final bytes = (await _request(
          'storage/v1/object/authenticated/nutriflow-photos/$owner/$id',
        )).bodyBytes;
        if (sha256.convert(bytes).toString() != id) {
          throw const FormatException();
        }
        _photos[id] = base64Encode(bytes);
      }
      item['photo'] = _photos[id];
    }
    return (revision, m);
  }
}
