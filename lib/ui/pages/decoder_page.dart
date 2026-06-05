import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../ble/lw003_decoder_export.dart';
import '../../viewmodels/ble_scan_view_model.dart';

/// Native `DecoderActivity`.
class DecoderPage extends StatefulWidget {
  const DecoderPage({super.key});

  @override
  State<DecoderPage> createState() => _DecoderPageState();
}

class _DecoderPageState extends State<DecoderPage> {
  final _rawController = TextEditingController();
  final _portController = TextEditingController();
  final _result = StringBuffer();

  WebViewController? _webController;
  Completer<void>? _pageReady;
  var _decoding = false;

  @override
  void dispose() {
    _rawController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<WebViewController> _ensureWebView() async {
    final existing = _webController;
    if (existing != null && _pageReady == null) {
      return existing;
    }

    final file = await Lw003DecoderExport.decoderHtmlFile();
    if (!await file.exists()) {
      throw StateError('file not exit,please export data first');
    }

    if (existing == null) {
      _pageReady = Completer<void>();
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (_pageReady != null && !_pageReady!.isCompleted) {
                _pageReady!.complete();
              }
            },
          ),
        );
      setState(() => _webController = controller);
      await Future<void>.delayed(Duration.zero);
      await controller.loadFile(file.path);
      await _pageReady!.future;
      _pageReady = null;
      return controller;
    }

    _pageReady = Completer<void>();
    await existing.loadFile(file.path);
    await _pageReady!.future;
    _pageReady = null;
    return existing;
  }

  String _formatDecoderResult(Object? value) {
    var text = value?.toString() ?? '';
    if (text.startsWith('"') && text.endsWith('"')) {
      try {
        text = jsonDecode(text) as String;
      } catch (_) {}
    }
    text = text.replaceAll(r'\\', '');
    try {
      final decoded = jsonDecode(text);
      return const JsonEncoder.withIndent('\t').convert(decoded);
    } catch (_) {
      return text;
    }
  }

  Future<void> _decode() async {
    if (_decoding) return;

    final raw = _rawController.text.replaceAll(' ', '');
    if (raw.isEmpty) {
      _showToast('please input raw data first');
      setState(() => _result.clear());
      return;
    }
    final portText = _portController.text.trim();
    if (portText.isEmpty) {
      _showToast('please input port first');
      setState(() => _result.clear());
      return;
    }
    final port = int.tryParse(portText);
    if (port == null) {
      _showToast('Para error!');
      setState(() => _result.clear());
      return;
    }

    setState(() {
      _decoding = true;
      _result.clear();
    });

    try {
      final controller = await _ensureWebView();
      final jsValue = await controller.runJavaScriptReturningResult(
        'Decoder(\'$raw\',$port)',
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      setState(() {
        _result
          ..clear()
          ..write(_formatDecoderResult(jsValue));
      });
    } on StateError catch (e) {
      _showToast(e.message);
      if (mounted) setState(() => _result.clear());
    } catch (e) {
      _showToast('$e');
      if (mounted) setState(() => _result.clear());
    } finally {
      if (mounted) setState(() => _decoding = false);
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 55,
        backgroundColor: BleScanViewModel.titleBarColor,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          'Decoder',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_webController != null)
            SizedBox(
              height: 0,
              width: 0,
              child: WebViewWidget(controller: _webController!),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                const Text('raw data', style: TextStyle(fontSize: 16, color: Color(0xFF333333))),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _rawController,
                    decoration: const InputDecoration(
                      hintText: 'please input raw data',
                      isDense: true,
                      border: UnderlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                const Text('port', style: TextStyle(fontSize: 16, color: Color(0xFF333333))),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _portController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      hintText: 'please input port',
                      isDense: true,
                      border: UnderlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 150,
              height: 45,
              child: ElevatedButton(
                onPressed: _decoding ? null : _decode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: BleScanViewModel.titleBarColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: _decoding
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('decode', style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
              child: Text(
                _result.toString(),
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  color: Color(0xFF333333),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
