import 'package:share_plus/share_plus.dart';

class ShareService {
  Future<void> shareBloodRequest({
    required String bloodType,
    required String location,
    required String hospital,
    required int units,
    required bool isUrgent,
  }) async {
    final urgentText = isUrgent ? '🚨 URGENT: ' : '';
    final message = '''
$urgentText BLOOD REQUEST - $bloodType

Patient needs $units unit${units > 1 ? 's' : ''} of $bloodType blood.

📍 Location: $location
🏥 Hospital: $hospital

Please contact us if you can help. Every donation saves lives!

Download Blood Connect app to respond to this request.
''';

    await Share.share(message, subject: 'Blood Request - $bloodType at $hospital');
  }

  Future<void> shareAppLink() async {
    await Share.share(
      'Download Blood Connect app to connect with blood donors and save lives!',
      subject: 'Blood Connect - Blood Donation App',
    );
  }
}

final shareServiceProvider = ShareService();
