import 'package:flutter_test/flutter_test.dart';

import 'package:eco_sensing_app/core/scan/eco_scan_uri.dart';

void main() {
  group('parseEcoScan', () {
    test('valid bind URI yields BindAction with code', () {
      expect(
        parseEcoScan('ecosensing://bind?code=AbC123'),
        const BindAction('AbC123'),
      );
    });

    test('tolerates surrounding whitespace and uppercase scheme/host', () {
      expect(
        parseEcoScan('  ECOSENSING://BIND?code=xyz \n'),
        const BindAction('xyz'),
      );
    });

    test('ignores extra query parameters', () {
      expect(
        parseEcoScan('ecosensing://bind?code=c1&v=2'),
        const BindAction('c1'),
      );
    });

    for (final raw in [
      'ecosensing://bind', // missing code
      'ecosensing://bind?code=', // empty code
      'ecosensing://bind?code=%20%20', // whitespace-only code
      'ecosensing://bind?code=%FF', // invalid UTF-8 percent-encoding
      'https://bind?code=abc', // wrong scheme
      'http://example.com/bind?code=abc',
      'ecosensing://trash?bin_id=1', // unknown host (not yet routed)
      'ecosensing://?code=abc', // no host
      'hello world', // not a URI
      '',
    ]) {
      test('rejects "$raw"', () {
        expect(parseEcoScan(raw), isA<UnrecognizedScan>());
      });
    }
  });
}
