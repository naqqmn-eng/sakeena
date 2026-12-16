import 'package:share_plus/share_plus.dart';

abstract class ShareService {
  Future<void> shareText(String text);
}

class FlutterShareService implements ShareService {
  const FlutterShareService();

  @override
  Future<void> shareText(String text) async {
    await Share.share(text);
  }
}
