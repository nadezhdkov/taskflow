import 'package:http/browser_client.dart' as browser;
import 'package:http/http.dart' as http;

// No Web, o refresh token vive num cookie httpOnly — o navegador só o anexa
// automaticamente em requisições cross-origin se `withCredentials` estiver
// ligado (equivalente a `credentials: 'include'` do fetch/XHR).
http.Client createHttpClient() => browser.BrowserClient()..withCredentials = true;
