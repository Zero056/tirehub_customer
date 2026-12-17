import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';

/// Opens the payment provider's card page.
/// Web preview: same tab, with a link back to this order afterwards. Phones: the system browser.
Future<void> openCheckout(String checkoutUrl, String order) async {
  if (kIsWeb) {
    final back = Uri.base.replace(fragment: '/orders/$order').toString();
    final sep = checkoutUrl.contains('?') ? '&' : '?';
    await launchUrl(Uri.parse('$checkoutUrl${sep}return=${Uri.encodeComponent(back)}'), webOnlyWindowName: '_self');
  } else {
    await launchUrl(Uri.parse(checkoutUrl), mode: LaunchMode.externalApplication);
  }
}
