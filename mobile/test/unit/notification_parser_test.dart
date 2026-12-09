import 'package:flutter_test/flutter_test.dart';
import 'package:fingrow/features/notifications_capture/notification_parser.dart';

void main() {
  group('NotificationParser Tests', () {
    test('Parses HDFC debit alert accurately', () {
      const title = 'HDFC Bank Alert';
      const body =
          'Alert: Rs 420.00 debited from HDFC Bank A/C **8192 on 15-NOV-26 to Starbucks. UPI Ref 928374182910. Avail Bal: Rs 82,400.00';

      final parsed = NotificationParser.parse(title: title, body: body);
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 42000);
      expect(parsed.direction, 'debit');
      expect(parsed.accountSuffix, '8192');
      expect(parsed.merchant, 'Starbucks');
      expect(parsed.referenceId, '928374182910');
    });

    test('Parses Google Pay UPI payment', () {
      const title = 'Paid to Chai Point';
      const body = '₹80.00 paid using HDFC Bank •• 8192 on 15 Nov';

      final parsed = NotificationParser.parse(
        title: title,
        body: body,
        packageName: 'com.google.android.apps.nbu.paisa.user',
      );

      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 8000);
      expect(parsed.direction, 'debit');
      expect(parsed.merchant, 'Chai Point');
    });

    test('Parses incoming credit transfer', () {
      const title = 'Salary Credited';
      const body = 'Dear Customer, your Ac **8192 is credited for INR 1,00,000.00 on 10-NOV-26 by INFOSYS LTD.';

      final parsed = NotificationParser.parse(title: title, body: body);
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 10000000);
      expect(parsed.direction, 'credit');
      expect(parsed.accountSuffix, '8192');
    });

    test('Ignores non-financial marketing notification', () {
      const title = '50% off on your next order!';
      const body = 'Order delicious biryani now on Swiggy and save big.';

      final parsed = NotificationParser.parse(title: title, body: body);
      expect(parsed, isNull);
    });
  });
}
