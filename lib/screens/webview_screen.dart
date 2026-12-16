import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MateriWebviewScreen extends StatefulWidget {
  final String url;
  final String judul;

  const MateriWebviewScreen({
    super.key,
    this.url = 'https://beinternetawesome.withgoogle.com/id_id',
    this.judul = 'Learning Materials',
  });

  @override
  State<MateriWebviewScreen> createState() => _MateriWebviewScreenState();
}

class _MateriWebviewScreenState extends State<MateriWebviewScreen> {
  late final WebViewController _controller;
  bool _loading = true;

 @override
void initState() {
  super.initState();

  _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) {
            setState(() => _loading = false);
          }
        },
      ),
    )
    ..loadRequest(Uri.parse(widget.url));
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.judul)),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
