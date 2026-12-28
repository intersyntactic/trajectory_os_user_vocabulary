import 'package:is_trajectory_os_user_vocabulary/is_trajectory_os_user_vocabulary.dart';
import 'package:test/test.dart';

void main() {
  final enspyr = Agency.parse('enspyr')!;
  final hart = Agency.parse('hart')!;

  test('an agency is lower-case letters and digits, from a letter', () {
    expect(Agency.parse('enspyr')?.name, 'enspyr');
    expect(Agency.parse('hart2')?.name, 'hart2');
    expect(Agency.parse('abcdefgh')?.name, 'abcdefgh');
    for (final s in [
      '',
      '2hart',
      'Hart',
      'en-spyr',
      'en_spyr',
      'hart ',
      'hart\n',
      // One longer than Agency.maxLength.
      'abcdefghi',
    ]) {
      expect(Agency.parse(s), isNull, reason: s);
    }
  });

  test('a numbered user is read back from its name, with its agency', () {
    expect(LoopUser.parse('is-enspyr-loop-7'), isA<NumberedLoopUser>());
    expect(LoopUser.parse('is-enspyr-loop-7')?.name, 'is-enspyr-loop-7');
    expect(Suit.parse('is-hart-suit-1'), isA<NumberedSuit>());
    expect(Suit.parse('is-hart-suit-1')?.name, 'is-hart-suit-1');

    final suit = NumberedSuit.parse('is-hart-suit-12')!;
    expect(suit.agency, hart);
    expect(suit.n, 12);
    expect(NumberedLoopUser.parse('is-enspyr-loop-999')?.agency, enspyr);
  });

  test('a numbered user built from its agency and number', () {
    expect(NumberedLoopUser.of(hart, 3)?.name, 'is-hart-loop-3');
    expect(NumberedSuit.of(enspyr, 999)?.name, 'is-enspyr-suit-999');
    expect(NumberedSuit.of(enspyr, 2), Suit.parse('is-enspyr-suit-2'));
    expect(NumberedLoopUser.of(hart, 0), isNull);
    expect(NumberedLoopUser.of(hart, 1000), isNull);
    expect(NumberedSuit.of(hart, -1), isNull);
  });

  test('root is the one user, as loop user and as suit', () {
    expect(LoopUser.parse('root'), same(OneUser.root));
    expect(Suit.parse('root'), same(OneUser.root));
    expect(OneUser.parse('root'), same(OneUser.root));
    expect(OneUser.root.name, 'root');
  });

  test('root is never a numbered user', () {
    expect(NumberedLoopUser.parse('root'), isNull);
    expect(NumberedSuit.parse('root'), isNull);
    expect(OneUser.parse('is-hart-suit-1'), isNull);
  });

  test('anything else is null, never a throw', () {
    for (final s in [
      // A name with no agency is no user.
      'loop-3',
      'is-loop-3',
      // Nor is one without the is- prefix.
      'hart-loop-3',
      'IS-hart-loop-3',
      'ishart-loop-3',
      'is-enspyr-loop-0',
      'is-enspyr-loop-07',
      'is-enspyr-loop-1000',
      'is-enspyr-loop-',
      'is-enspyr-loop-1\n',
      'is-enspyr-suit-3',
      'is-Enspyr-loop-3',
      'is-en-spyr-loop-3',
      'is-abcdefghi-loop-3',
      'is--loop-3',
      'is-enspyr--loop-3',
      'is-enspyr-loop',
      'Root',
      'root\n',
      ' root',
      '',
      'is-enspyr-loop-99999999999999999999',
    ]) {
      expect(LoopUser.parse(s), isNull, reason: s);
    }
    expect(Suit.parse('suit-3'), isNull);
    expect(Suit.parse('is-hart-loop-3'), isNull);
  });

  test('users differ by role, agency and number', () {
    expect(Suit.parse('is-hart-suit-3'), Suit.parse('is-hart-suit-3'));
    expect(
      Suit.parse('is-hart-suit-3'),
      isNot(LoopUser.parse('is-hart-loop-3')),
    );
    expect(Suit.parse('is-hart-suit-3'), isNot(Suit.parse('is-enspyr-suit-3')));
    expect(Suit.parse('is-hart-suit-3'), isNot(Suit.parse('is-hart-suit-4')));
  });

  test('every suit is numbered or the one user', () {
    String kind(Suit suit) => switch (suit) {
      NumberedSuit() => 'numbered',
      OneUser() => 'one',
    };
    expect(kind(Suit.parse('is-enspyr-suit-2')!), 'numbered');
    expect(kind(OneUser.root), 'one');
  });

  group('driver users', driverUsers);
}

void driverUsers() {
  final hart = Agency.parse('hart')!;
  final enspyr = Agency.parse('enspyr')!;

  test('a driver user is its agency, its role, then its suit\'s number', () {
    final suit = NumberedSuit.of(hart, 2)!;
    expect(ProgramDriverUser.of(suit).name, 'is-hart-program-driver-2');
    expect(FileDriverUser.of(suit).name, 'is-hart-file-driver-2');
    expect(
      ProgramDriverUser.ofRoot(enspyr).name,
      'is-enspyr-program-driver-root',
    );
    expect(FileDriverUser.ofRoot(enspyr).name, 'is-enspyr-file-driver-root');
  });

  test('a driver user is read back to its agency and suit', () {
    final suit = NumberedSuit.of(hart, 2)!;
    for (final user in [
      ProgramDriverUser.of(suit),
      ProgramDriverUser.ofRoot(enspyr),
    ]) {
      expect(ProgramDriverUser.parse(user.name), user);
    }
    for (final user in [FileDriverUser.of(suit), FileDriverUser.ofRoot(hart)]) {
      expect(FileDriverUser.parse(user.name), user);
    }
    expect(ProgramDriverUser.parse('is-hart-program-driver-2')?.suit, suit);
    expect(
      FileDriverUser.parse('is-enspyr-file-driver-root')?.suit,
      same(OneUser.root),
    );
    expect(FileDriverUser.parse('is-enspyr-file-driver-root')?.agency, enspyr);
  });

  test("root's drivers differ by agency", () {
    expect(
      ProgramDriverUser.ofRoot(hart),
      isNot(ProgramDriverUser.ofRoot(enspyr)),
    );
  });

  test('one role\'s driver user is never the other\'s, nor a suit', () {
    expect(FileDriverUser.parse('is-hart-program-driver-2'), isNull);
    expect(ProgramDriverUser.parse('is-hart-file-driver-root'), isNull);
    expect(Suit.parse('is-hart-program-driver-2'), isNull);
    expect(ProgramDriverUser.ofRoot(hart), isNot(FileDriverUser.ofRoot(hart)));
    for (final s in [
      // No agency: no plain driver names.
      'program-driver-2',
      'program-driver-root',
      'is-program-driver-2',
      'is-program-driver-hart-2',
      // No is- prefix.
      'hart-program-driver-2',
      // The number alone, without the word suit.
      'is-hart-program-driver-suit-2',
      'is-hart-program-driver-loop-2',
      'is-hart-program-driver-1000',
      'is-hart-program-driver-02',
      'is-hart-program-driver-',
      'is-hart-driver-2',
      'is-hart-program-driver-root\n',
      'is-hart-program-driver-Root',
    ]) {
      expect(ProgramDriverUser.parse(s), isNull, reason: s);
    }
  });

  test('the longest driver user is within Linux\'s 32 characters', () {
    final longest = Agency.parse('a' * Agency.maxLength)!;
    final suit = NumberedSuit.of(longest, 999)!;
    expect([
      for (final user in [
        ProgramDriverUser.of(suit),
        ProgramDriverUser.ofRoot(longest),
        FileDriverUser.of(suit),
        FileDriverUser.ofRoot(longest),
      ])
        user.name.length,
    ], everyElement(lessThanOrEqualTo(32)));
  });
}
