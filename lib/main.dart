import 'package:flutter/material.dart';
import 'package:webview_cef/webview_cef.dart';

void main() {
  runApp(const CefDemoApp());
}

class CefDemoApp extends StatelessWidget {
  const CefDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter CEF Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const CefBrowserPage(),
    );
  }
}

class CefBrowserPage extends StatefulWidget {
  const CefBrowserPage({super.key});

  @override
  State<CefBrowserPage> createState() => _CefBrowserPageState();
}

class _CefBrowserPageState extends State<CefBrowserPage> {
  static const _initialUrl = 'https://flutter.dev';

  late final WebViewController _controller;
  late final TextEditingController _addressController;

  String _title = 'Initializing CEF...';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: _initialUrl);
    _controller = WebviewManager().createWebView(
      loading: const Center(child: CircularProgressIndicator()),
      injectUserScripts: InjectUserScripts()
        ..add(
          UserScript(
            "console.log('Flutter CEF demo: page load started')",
            ScriptInjectTime.LOAD_START,
          ),
        ),
    );
    _initializeCef();
  }

  Future<void> _initializeCef() async {
    await WebviewManager().initialize(userAgent: 'FlutterCefDemo/0.1');

    _controller.setWebviewListener(
      WebviewEventsListener(
        onTitleChanged: (title) => setState(() => _title = title),
        onUrlChanged: (url) => _addressController.text = url,
        onLoadStart: (_, __) => setState(() => _isLoading = true),
        onLoadEnd: (_, __) => setState(() => _isLoading = false),
      ),
    );

    await _controller.initialize(_initialUrl);

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _addressController.dispose();
    _controller.dispose();
    WebviewManager().quit();
    super.dispose();
  }

  void _loadAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;

    final uri = Uri.tryParse(trimmed);
    final hasScheme = uri != null && uri.hasScheme;
    final url = hasScheme ? trimmed : 'https://$trimmed';

    _addressController.text = url;
    _controller.loadUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title.isEmpty ? 'Flutter CEF Demo' : _title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: _controller.goBack,
                  icon: const Icon(Icons.arrow_back),
                ),
                IconButton(
                  tooltip: 'Forward',
                  onPressed: _controller.goForward,
                  icon: const Icon(Icons.arrow_forward),
                ),
                IconButton(
                  tooltip: 'Reload',
                  onPressed: _controller.reload,
                  icon: const Icon(Icons.refresh),
                ),
                IconButton(
                  tooltip: 'Open CEF DevTools',
                  onPressed: _controller.openDevTools,
                  icon: const Icon(Icons.developer_mode),
                ),
                Expanded(
                  child: TextField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      labelText: 'URL',
                    ),
                    onSubmitted: _loadAddress,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _loadAddress(_addressController.text),
                  child: const Text('Go'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: _controller,
            builder: (_, isReady, __) {
              return isReady
                  ? _controller.webviewWidget
                  : _controller.loadingWidget;
            },
          ),
          if (_isLoading)
            const LinearProgressIndicator(minHeight: 3),
        ],
      ),
    );
  }
}
