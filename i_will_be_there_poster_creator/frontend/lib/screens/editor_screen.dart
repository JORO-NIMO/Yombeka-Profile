import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../services/api_service.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({Key? key}) : super(key: key);

  @override
  _EditorScreenState createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  InAppWebViewController? _webViewController;
  WebSocketChannel? _channel;
  Timer? _syncTimer;
  String? _eventId;
  String _eventName = 'New Event';
  bool _isSaving = false;
  bool _isDownloading = false;
  bool _isWebViewReady = false;

  final TextEditingController _eventNameController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, String?>?;
    if (args != null) {
      _eventId = args['eventId'];
      _eventName = args['eventName'] ?? 'New Event';
      _eventNameController.text = _eventName;
    }
  }

  @override
  void initState() {
    super.initState();
    _connectWebSocket();
  }

  void _connectWebSocket() {
    final apiService = Provider.of<AppState>(context, listen: false).apiService;
    final token = apiService.token;
    // Use wss for production if your server supports it
    final wsUrl = '${apiService.baseUrl.replaceFirst('http', 'ws')}/ws?token=$token&eventId=$_eventId';
    _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

    _channel!.stream.listen((message) {
      final data = jsonDecode(message);
      if (data['type'] == 'canvas_update' && _webViewController != null) {
        // Prevent re-broadcasting the update we just received
        _webViewController?.evaluateJavascript(source: 'window.loadFabricData(${jsonEncode(data['payload'])}, true);');
      }
    });
  }

  void _startAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _sendCanvasData();
    });
  }

  Future<void> _sendCanvasData() async {
    if (_webViewController == null || _channel == null) return;
    final fabricData = await _webViewController!.evaluateJavascript(source: 'window.getFabricData();');
    if (fabricData != null) {
      _channel!.sink.add(jsonEncode({
        'type': 'canvas_update',
        'payload': fabricData,
      }));
    }
  }

  Future<void> _saveEvent() async {
    if (_webViewController == null) return;
    setState(() => _isSaving = true);

    final fabricDataString = await _webViewController!.evaluateJavascript(source: 'window.getFabricData();');
    final fabricData = jsonDecode(fabricDataString);

    final apiService = Provider.of<AppState>(context, listen: false).apiService;

    try {
      final result = await apiService.saveEvent(
        eventId: _eventId,
        name: _eventNameController.text,
        posterData: fabricData,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event saved successfully!'), backgroundColor: Colors.green),
        );
        if (_eventId == null) {
          setState(() {
            _eventId = result['id'].toString();
          });
          // Re-connect websocket with the new event ID
          _channel?.sink.close();
          _connectWebSocket();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving event: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _downloadPdf() async {
    if (_eventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please save the event before downloading.'), backgroundColor: Colors.orange),
      );
      return;
    }
    setState(() => _isDownloading = true);
    final apiService = Provider.of<AppState>(context, listen: false).apiService;
    try {
      await apiService.downloadPdf(_eventId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF download started! Check your downloads folder.'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error downloading PDF: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _channel?.sink.close();
    _eventNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_eventId == null ? 'Create Event' : 'Edit Event'),
        actions: [
          if (_isDownloading)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _downloadPdf,
              tooltip: 'Download as PDF',
            ),
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveEvent,
              tooltip: 'Save Event',
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _eventNameController,
              decoration: const InputDecoration(
                labelText: 'Event Name',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _eventName = value,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                InAppWebView(
                  initialFile: 'assets/fabric_editor.html',
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                  },
                  onLoadStop: (controller, url) {
                     setState(() {
                      _isWebViewReady = true;
                    });
                    _webViewController?.evaluateJavascript(source: 'window.loadFabricDataFromEvent($_eventId);');
                    _startAutoSync();
                  },
                  onConsoleMessage: (controller, consoleMessage) {
                    print(consoleMessage);
                  },
                ),
                if (!_isWebViewReady)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildToolbar(),
    );
  }

  Widget _buildToolbar() {
    return BottomAppBar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            _ToolbarButton(
              icon: Icons.text_fields,
              label: 'Text',
              onPressed: () => _webViewController?.evaluateJavascript(source: "window.addText('New Text');"),
            ),
            _ToolbarButton(
              icon: Icons.image,
              label: 'Image',
              onPressed: () async {
                final apiService = Provider.of<AppState>(context, listen: false).apiService;
                final imageUrl = await apiService.uploadImage();
                if (imageUrl != null) {
                  _webViewController?.evaluateJavascript(source: "window.addImage('$imageUrl');");
                }
              },
            ),
             _ToolbarButton(
              icon: Icons.delete,
              label: 'Delete',
              onPressed: () => _webViewController?.evaluateJavascript(source: "window.deleteSelected();"),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _ToolbarButton({required this.icon, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: Icon(icon), onPressed: onPressed, tooltip: label),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
