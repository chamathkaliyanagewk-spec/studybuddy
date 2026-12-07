import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/validators.dart';

void main() {
  group('email', () {
    test('rejects empty and badly formed addresses', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('   '), isNotNull);
      expect(Validators.email('student'), isNotNull);
      expect(Validators.email('student@'), isNotNull);
    });

    test('accepts a normal address', () {
      expect(Validators.email('student@example.com'), isNull);
    });
  });

  group('password', () {
    test('needs at least 6 characters', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirmation must match', () {
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
      expect(Validators.confirmPassword('abc124', 'abc123'), isNotNull);
      expect(Validators.confirmPassword('', 'abc123'), isNotNull);
    });
  });

  group('requiredText', () {
    test('rejects empty text', () {
      expect(Validators.requiredText('  ', label: 'Title'), 'Title is required');
    });

    test('rejects text that is too long', () {
      final result = Validators.requiredText('a' * 11, label: 'Title', maxLength: 10);
      expect(result, contains('10 characters'));
    });

    test('accepts valid text', () {
      expect(Validators.requiredText('Biology', label: 'Title', maxLength: 10), isNull);
    });
  });
}
