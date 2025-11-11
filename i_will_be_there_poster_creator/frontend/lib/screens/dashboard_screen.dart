import 'package:flutter/material.dart';
import 'editor_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // For MVP: a simple list of events/templates
  List<Map<String, dynamic>> events = [
    {
      'id': 'demo-1',
      'event_name': 'Community Meetup',
      'poster_data': 'sample-template-1'
    }
  ];

  void _createNew() {
    Navigator.pushNamed(context, '/editor');
  }

  void _openEvent(Map<String, dynamic> ev) {
    Navigator.pushNamed(context, '/editor', arguments: ev);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(onPressed: _createNew, child: Text('Create Poster')),
            SizedBox(height: 12),
            Text('Your Events / Templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: events.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(events[i]['event_name']),
                  trailing: Icon(Icons.arrow_forward),
                  onTap: () => _openEvent(events[i]),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
