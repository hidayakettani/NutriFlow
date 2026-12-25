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
      if (_token != null && !path.contains('grant_type=refresh_token'))
        'Authorization': 'Bearer $_token',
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
      Object? code;
      try {
        final body = jsonDecode(utf8.decode(r.bodyBytes));
        if (body is Map) {
          code = body['error_code'] ?? body['code'] ?? body['error'];
        }
      } on FormatException {
        // A proxy can return HTML. Never display server responses verbatim.
      }
      if (code == 'over_email_send_rate_limit') {
        throw const CloudError(
          'Se alcanzó el límite de correos. Esperá antes de pedir otro.',
        );
      }
      if (r.statusCode == 429) {
        throw const CloudError('Demasiados intentos. Esperá un momento.');
      }
      if (r.statusCode >= 500) {
        throw const CloudError(
          'El servicio no está disponible. Probá de nuevo más tarde.',
        );
      }
      if (path.contains('refresh_token') ||
          (path == 'auth/v1/user' &&
              (r.statusCode == 401 || r.statusCode == 403))) {
        throw expired;
      }
      if (path.startsWith('auth/')) {
        throw CloudError(switch (code) {
          'email_address_not_authorized' => 'El servicio de correo todavía no puede enviar confirmaciones a esta dirección. Contactá al administrador de NutriFlow.',
          'email_not_confirmed' => 'Falta confirmar tu correo. Abrí el enlace que recibiste y después iniciá sesión.',
          'email_address_invalid' || 'validation_failed' =>
            'Revisá la dirección de correo y los datos ingresados.',
          'invalid_credentials' => 'El correo o la contraseña no coinciden. Si todavía no tenés cuenta, elegí Crear cuenta.',
          'user_already_exists' || 'email_exists' =>
            'Ya existe una cuenta con ese correo. Elegí Iniciar sesión.',
          'weak_password' =>
            'Elegí una contraseña más larga y difícil de adivinar.',
          'signup_disabled' || 'email_provider_disabled' => 'El acceso solicitado no está habilitado. Contactá al administrador de NutriFlow.',
          _ => 'No pudimos completar la solicitud de acceso. Revisá tus datos o seguí usando la biblioteca local.',
        });
      }
      if (r.statusCode == 401) throw expired;
      if (path.startsWith('storage/') &&
          data is List<int> &&
          (code == 'Duplicate' ||
              code == 'ResourceAlreadyExists' ||
              code == 'KeyAlreadyExists' ||
              r.statusCode == 409)) {
        final stored = await _request(
          path.replaceFirst('object/', 'object/authenticated/'),
        );
        if (sha256.convert(stored.bodyBytes).toString() !=
            uri.pathSegments.last) {
          throw const CloudError(
            'No pudimos verificar la foto. No se guardaron los cambios en la nube.',
          );
        }
        return stored;
      }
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

  Future<void> requestReset(String address) async {
    await _request('auth/v1/recover', data: {'email': address.trim()});
  }

  // This short-lived session is separate from the cookbook and never persisted.
  Future<String> recoveryEmail(String token) async {
    if (!configured || token.isEmpty) throw expired;
    _token = token;
    final user = jsonDecode(
      utf8.decode((await _request('auth/v1/user')).bodyBytes),
    );
    final address = user['email'] as String;
    if (address.isEmpty) throw expired;
    email = address;
    return address;
  }

  Future<void> changePassword(String password) async {
    if (!configured || _token == null || email.isEmpty) throw expired;
    final r = await client
        .put(
          Uri.parse('$url/auth/v1/user'),
          headers: {
            'apikey': key,
            'Authorization': 'Bearer $_token',
            'Content-Type': 'application/json; charset=utf-8',
          },
          body: jsonEncode({'password': password}),
        )
        .timeout(const Duration(seconds: 30));
    if (r.statusCode == 401 || r.statusCode == 403) throw expired;
    if (r.statusCode == 422 || r.statusCode == 400) {
      throw const CloudError(
        'Probá una contraseña más fuerte y distinta de la anterior.',
      );
    }
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw const CloudError(
        'No pudimos guardar la contraseña. Volvé a intentar en unos minutos.',
      );
    }
    _token = null;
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
