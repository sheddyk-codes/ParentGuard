import 'package:flutter_test/flutter_test.dart';
import 'package:parentguard/main.dart';
import 'package:parentguard/state/demo_state.dart';

void main() {
  group('pairing', () {
    test('a code works once, then it is used up', () {
      final s = DemoState();
      final code = s.createPairingCode();
      expect(s.tryPair(code), PairResult.ok);
      expect(s.tryPair(code), PairResult.wrong);
    });

    test('a wrong code is rejected', () {
      final s = DemoState();
      s.createPairingCode(); // codes always start at 100000, never 000000
      expect(s.tryPair('000000'), PairResult.wrong);
    });

    test('an expired code is rejected', () {
      final s = DemoState();
      s.createPairingCode();
      s.pairingExpiresAt = DateTime.now().subtract(const Duration(minutes: 1));
      expect(s.tryPair(s.pairingCode!), PairResult.expired);
    });

    test('spaces in the typed code are ignored', () {
      final s = DemoState();
      final code = s.createPairingCode();
      final spaced = '${code.substring(0, 3)} ${code.substring(3)}';
      expect(s.tryPair(spaced), PairResult.ok);
    });
  });

  group('screen-share consent', () {
    test('nothing is shared until the child approves', () {
      final s = DemoState();
      expect(s.shareStatus, ShareStatus.idle);
      s.requestShare();
      expect(s.shareStatus, ShareStatus.waiting);
      s.approveShare();
      expect(s.shareStatus, ShareStatus.active);
    });

    test('approve without a request does nothing', () {
      final s = DemoState();
      s.approveShare();
      expect(s.shareStatus, ShareStatus.idle);
    });

    test('the child can decline', () {
      final s = DemoState();
      s.requestShare();
      s.declineShare();
      expect(s.shareStatus, ShareStatus.declined);
    });

    test('the child can stop an active session', () {
      final s = DemoState();
      s.requestShare();
      s.approveShare();
      s.stopShare(byChild: true);
      expect(s.shareStatus, ShareStatus.ended);
    });

    test('every step is written to the consent history', () {
      final s = DemoState();
      final before = s.consentLog.length;
      s.requestShare();
      s.approveShare();
      s.stopShare(byChild: false);
      expect(s.consentLog.length, before + 3);
    });
  });

  group('limits', () {
    test('reaching the limit is detected', () {
      final s = DemoState();
      final social = s.limits.first;
      expect(social.reached, isFalse);
      s.setLimit(social, social.usedMin);
      expect(social.reached, isTrue);
    });

    test("today's total adds up to 2h 15m", () {
      expect(DemoState().totalUsedMin, 135);
    });
  });

  testWidgets('launcher shows the parent and child entry points',
      (tester) async {
    await tester.pumpWidget(const ParentGuardApp());
    expect(find.text('ParentGuard'), findsWidgets);
    expect(find.text('Parent app'), findsOneWidget);
  });
}
