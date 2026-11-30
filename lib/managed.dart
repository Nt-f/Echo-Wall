import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The settings a device's manager set for the app: Android's managed configurations (res/xml/app_restrictions.xml).
/// On an Echo that is hassmic's settings page (Screen & apps, "Echo-Wall settings"): it reads the list from the APK
/// and hands the values back as this app's restrictions.  Read at start and whenever Android says they changed.
class Managed extends ChangeNotifier {
  static const _ch = MethodChannel('echo_screen/settings');
  Map<String, String> values = const {};

  Managed() {
    _ch.setMethodCallHandler((m) async { if (m.method == 'changed') await load(); });
    load();
  }

  Future<void> load() async {
    try {
      final m = await _ch.invokeMapMethod<String, String>('get') ?? const {};
      if (!mapEquals(m, values)) { values = m; notifyListeners(); }
    } catch (_) {/* not on Android, or an older engine */}
  }

  /// as the app's settings keys (photos.dart), over what hassmic's /kiosk/config had (Echo Local's "Screen app
  /// settings"); the layout's (the Echo-Wall integration's panel) still win over both (Layout.settingsOver)
  Map<String, String> over(Map<String, String> base) => {
        ...base,
        for (final (k, s) in const [('immich_url', 'immich.url'), ('immich_key', 'immich.key'), ('immich_album', 'immich.album'),
            ('photos_minutes', 'photos.minutes')])
          if ((values[k] ?? '').isNotEmpty) s: values[k]!,
      };
}
