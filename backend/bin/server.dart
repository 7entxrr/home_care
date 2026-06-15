import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

late final Connection _db;

Future<void> main() async {
  final env = Platform.environment;

  _db = await Connection.open(
    Endpoint(
      host: env['DB_HOST'] ?? 'localhost',
      port: int.tryParse(env['DB_PORT'] ?? '') ?? 5432,
      database: env['DB_NAME'] ?? 'home_care',
      username: env['DB_USER'] ?? env['USER'] ?? 'postgres',
      password: env['DB_PASSWORD'],
    ),
    // Local Homebrew Postgres does not use SSL.
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );
  print('Connected to PostgreSQL.');

  final router = Router()
    ..get('/health', _health)
    ..post('/users', _saveUser)
    ..get('/users', _listUsers)
    ..post('/messages', _saveMessage)
    ..get('/messages', _listMessages);

  final handler =
      const Pipeline().addMiddleware(logRequests()).addHandler(router.call);

  final port = int.tryParse(env['PORT'] ?? '') ?? 8080;
  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
  print('Backend listening on http://${server.address.host}:${server.port}');
}

Response _health(Request request) => Response.ok('ok');

Future<Response> _saveUser(Request request) async {
  final Map<String, dynamic> body;
  try {
    body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  } catch (_) {
    return _json(400, {'error': 'Invalid JSON body'});
  }

  final id = (body['id'] as String?)?.trim();
  final name = (body['name'] as String?)?.trim();
  final phoneNumber = (body['phone_number'] as String?)?.trim();

  if (id == null || id.isEmpty) {
    return _json(400, {'error': 'id is required'});
  }
  if (name == null || name.isEmpty) {
    return _json(400, {'error': 'name is required'});
  }
  if (phoneNumber == null || phoneNumber.isEmpty) {
    return _json(400, {'error': 'phone_number is required'});
  }

  // Insert, or update name/phone if this user logged in before.
  await _db.execute(
    Sql.named('''
      INSERT INTO users (id, name, phone_number)
      VALUES (@id, @name, @phone)
      ON CONFLICT (id) DO UPDATE
        SET name = EXCLUDED.name,
            phone_number = EXCLUDED.phone_number,
            updated_at = now()
    '''),
    parameters: {'id': id, 'name': name, 'phone': phoneNumber},
  );

  return _json(200, {'saved': true, 'id': id});
}

Future<Response> _listUsers(Request request) async {
  final result = await _db.execute(
    'SELECT id, name, phone_number, created_at, updated_at FROM users ORDER BY updated_at DESC',
  );

  final users = result.map((row) {
    final map = row.toColumnMap();
    return {
      'id': map['id'],
      'name': map['name'],
      'phone_number': map['phone_number'],
      'created_at': map['created_at']?.toString(),
      'updated_at': map['updated_at']?.toString(),
    };
  }).toList();

  return _json(200, {'users': users});
}

Future<Response> _saveMessage(Request request) async {
  final Map<String, dynamic> body;
  try {
    body = jsonDecode(await request.readAsString()) as Map<String, dynamic>;
  } catch (_) {
    return _json(400, {'error': 'Invalid JSON body'});
  }

  final userId = (body['user_id'] as String?)?.trim();
  final content = (body['content'] as String?)?.trim();

  if (userId == null || userId.isEmpty) {
    return _json(400, {'error': 'user_id is required'});
  }
  if (content == null || content.isEmpty) {
    return _json(400, {'error': 'content is required'});
  }

  final result = await _db.execute(
    Sql.named('''
      INSERT INTO messages (user_id, content)
      VALUES (@user_id, @content)
      RETURNING id, content, created_at
    '''),
    parameters: {'user_id': userId, 'content': content},
  );

  final row = result.first.toColumnMap();
  return _json(200, {
    'saved': true,
    'message': {
      'id': row['id'],
      'content': row['content'],
      'created_at': row['created_at']?.toString(),
    },
  });
}

Future<Response> _listMessages(Request request) async {
  final userId = request.url.queryParameters['user_id']?.trim();
  if (userId == null || userId.isEmpty) {
    return _json(400, {'error': 'user_id query parameter is required'});
  }

  final result = await _db.execute(
    Sql.named('''
      SELECT id, content, created_at
      FROM messages
      WHERE user_id = @user_id
      ORDER BY created_at DESC
    '''),
    parameters: {'user_id': userId},
  );

  final messages = result.map((row) {
    final map = row.toColumnMap();
    return {
      'id': map['id'],
      'content': map['content'],
      'created_at': map['created_at']?.toString(),
    };
  }).toList();

  return _json(200, {'messages': messages});
}

Response _json(int status, Object body) => Response(
      status,
      body: jsonEncode(body),
      headers: {'Content-Type': 'application/json'},
    );
