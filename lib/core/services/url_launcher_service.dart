import 'package:url_launcher/url_launcher.dart';

abstract class UrlLauncherService {
  Future<bool> launchExternalUrl(String url);
}

class FlutterUrlLauncherService implements UrlLauncherService {
  const FlutterUrlLauncherService();

  @override
  Future<bool> launchExternalUrl(String url) async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
