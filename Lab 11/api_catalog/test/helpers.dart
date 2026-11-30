import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final String productFixture = File('test/fixtures/product.json').readAsStringSync();

String pageJson() =>
    '{"products": [$productFixture], "total": 1, "skip": 0, "limit": 20}';

// Bytes + utf-8 header, so fixtures with non-ASCII characters do not break.
http.Response jsonResponse(String body, int status) => http.Response.bytes(
      utf8.encode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// A client that always answers with one product on a page.
http.Client okClient() => MockClient((_) async => jsonResponse(pageJson(), 200));

/// A client that always answers 500.
http.Client failingClient() =>
    MockClient((_) async => jsonResponse('{"message":"boom"}', 500));
