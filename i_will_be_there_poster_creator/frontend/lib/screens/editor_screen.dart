import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:uuid/uuid.dart';
import '../services/api_service.dart';
import 'package:provider/provider.dart';
import '../main.dart';

// Minimal poster editor demonstrating draggable, resizable, rotatable text and images
// - Uses Stack and Positioned for objects
// - Each object keeps its own transform
// - Can export canvas to PNG (bytes)

class PosterObject {
  String id;
  String type; // 'text' or 'image'
  String text;
  String? imageUrl; // optional
  Offset position;
  double scale;
  double rotation; // radians
  Color color;
  double fontSize;

  PosterObject.text(this.text)
      : id = Uuid().v4(),
        type = 'text',
        imageUrl = null,
        position = Offset(100, 100),
        scale = 1,
        rotation = 0,
        color = Colors.black,
        fontSize = 28;

  PosterObject.image(String url)
      : id = Uuid().v4(),
        type = 'image',
        text = '',
        imageUrl = url,
        position = Offset(60, 60),
        scale = 1,
        rotation = 0,
        color = Colors.white,
        fontSize = 12;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'text': text,
        'imageUrl': imageUrl,
        'x': position.dx,
        'y': position.dy,
        'scale': scale,
        'rotation': rotation,
        'color': color.value,
        'fontSize': fontSize,
      };

  static PosterObject fromJson(Map<String, dynamic> j) {
    if (j['type'] == 'image') {
      final p = PosterObject.image(j['imageUrl'] ?? '');
      p.id = j['id'];
      p.position = Offset((j['x'] ?? 0).toDouble(), (j['y'] ?? 0).toDouble());
      p.scale = (j['scale'] ?? 1).toDouble();
      p.rotation = (j['rotation'] ?? 0).toDouble();
      return p;
    } else {
      final p = PosterObject.text(j['text'] ?? '');
      p.id = j['id'];
      p.position = Offset((j['x'] ?? 0).toDouble(), (j['y'] ?? 0).toDouble());
      p.scale = (j['scale'] ?? 1).toDouble();
      p.rotation = (j['rotation'] ?? 0).toDouble();
      p.color = Color((j['color'] ?? Colors.black.value));
      p.fontSize = (j['fontSize'] ?? 28).toDouble();
      return p;
    }
  }
}

class EditorScreen extends StatefulWidget {
  @override
  _EditorScreenState createState() => _EditorScreenState();
}

    }
  }

  Map<String, dynamic> _serializePoster() {
    return {
      'width': 600,
      'height': 800,
      'objects': objects.map((o) => o.toJson()).toList(),
    };
  }

  Future<void> _saveTemplate() async {
    // For MVP, if token exists use backend, otherwise show JSON
    final posterJson = _serializePoster();
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.token != null) {
      final api = ApiService();
      final res = await api.saveTemplate(appState.token!, {
        'event_name': 'Saved Template',
        'date': '',
        'time': '',
        'location': '',
        'poster_data': posterJson,
      });
      if (res != null && res['id'] != null) {
        showDialog(context: context, builder: (_) => AlertDialog(title: Text('Saved'), content: Text('Template saved with id ${res['id']}')));
      } else {
        showDialog(context: context, builder: (_) => AlertDialog(title: Text('Error'), content: Text('Failed to save')));
      }
    } else {
      showDialog(context: context, builder: (_) => AlertDialog(title: Text('Poster JSON'), content: SingleChildScrollView(child: Text(posterJson.toString()))));
    }
  }
}

class _EditorScreenState extends State<EditorScreen> {
  GlobalKey _canvasKey = GlobalKey();
  List<PosterObject> objects = [];
  String selectedId = '';

  @override
  void initState() {
    super.initState();
    // Add sample fields
    objects.add(PosterObject.text('Event Name'));
    objects.add(PosterObject.text('Date: 2025-11-11'));
    objects.add(PosterObject.text('Time: 6:00 PM'));
    objects.add(PosterObject.text('Location: Example Hall'));
    objects.add(PosterObject.image('assets/sample_logo.png'));
  }

  PosterObject? get selected => objects.firstWhere((o) => o.id == selectedId, orElse: () => objects.isEmpty ? null : objects.first);

  void _addText() {
    setState(() {
      final p = PosterObject.text('New Text');
      p.position = Offset(80, 200);
      objects.add(p);
      selectedId = p.id;
    });
  }

  void _addLogo() {
    setState(() {
      final p = PosterObject.image('assets/sample_logo.png');
      p.position = Offset(120, 120);
      objects.add(p);
      selectedId = p.id;
    });
  }

  Future<Uint8List?> _exportPng() async {
    try {
      RenderRepaintBoundary boundary = _canvasKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData.buffer.asUint8List();
    } catch (e) {
      print('Export error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Poster Editor'),
        actions: [
          IconButton(
            icon: Icon(Icons.save_alt),
            onPressed: () async {
              final bytes = await _exportPng();
              if (bytes != null) {
                // In a real app: upload to backend or save to gallery/filesystem
                showDialog(context: context, builder: (_) => AlertDialog(title: Text('Exported'), content: Text('PNG bytes length: ${bytes.length}')));
              }
            },
          )
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Center(
              child: RepaintBoundary(
                key: _canvasKey,
                child: Container(
                  width: 600,
                  height: 800,
                  color: Colors.white,
                  child: Stack(
                    children: objects.map((o) => _buildObjectWidget(o)).toList(),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton(onPressed: _addText, child: Text('Add Text')),
                  ElevatedButton(onPressed: _addLogo, child: Text('Add Logo')),
                  ElevatedButton(onPressed: _saveTemplate, child: Text('Save Template')),
                  SizedBox(height: 10),
                  Text('Selected:'),
                  if (selected != null)
                    Expanded(child: _inspector(selected!))
                  else
                    Text('None')
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _inspector(PosterObject o) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (o.type == 'text') ...[
            TextField(
              controller: TextEditingController(text: o.text),
              onChanged: (v) => setState(() => o.text = v),
              decoration: InputDecoration(labelText: 'Text'),
            ),
            Row(children: [Text('Font size'), Expanded(child: Slider(value: o.fontSize, min: 8, max: 80, onChanged: (v) => setState(() => o.fontSize = v)))]),
            Row(children: [Text('Color'), SizedBox(width: 8), GestureDetector(onTap: () {}, child: Container(width: 24, height: 24, color: o.color))])
          ],
          if (o.type == 'image') Text('Image: ${o.imageUrl}'),
          SizedBox(height: 12),
          Text('Transform'),
          Row(children: [Text('Scale'), Expanded(child: Slider(value: o.scale, min: 0.2, max: 3.0, onChanged: (v) => setState(() => o.scale = v))) ]),
          Row(children: [Text('Rotation'), Expanded(child: Slider(value: o.rotation, min: -3.14, max: 3.14, onChanged: (v) => setState(() => o.rotation = v))) ]),
          SizedBox(height: 12),
          ElevatedButton(onPressed: () => _delete(o), child: Text('Delete'))
        ],
      ),
    );
  }

  void _delete(PosterObject o) => setState(() => objects.removeWhere((x) => x.id == o.id));

  Widget _buildObjectWidget(PosterObject o) {
    final isSelected = o.id == selectedId || (selectedId == '' && objects.indexOf(o) == 0);
    return Positioned(
      left: o.position.dx,
      top: o.position.dy,
      child: GestureDetector(
        onTap: () => setState(() => selectedId = o.id),
        onPanUpdate: (details) => setState(() => o.position += details.delta),
        onScaleUpdate: (details) {
          // Combine scale and rotation
          setState(() {
            if (details.scale != 1.0) o.scale = (o.scale * details.scale).clamp(0.2, 5.0);
            o.rotation += details.rotation;
          });
        },
        child: Transform.rotate(
          angle: o.rotation,
          child: Transform.scale(
            scale: o.scale,
            child: Container(
              decoration: isSelected ? BoxDecoration(border: Border.all(color: Colors.blueAccent)) : null,
              padding: EdgeInsets.all(4),
              child: o.type == 'text'
                  ? Text(o.text, style: TextStyle(fontSize: o.fontSize, color: o.color))
                  : Image.asset(o.imageUrl ?? '', width: 120, height: 120),
            ),
          ),
        ),
      ),
    );
  }
}
