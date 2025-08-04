import 'package:flutter/material.dart';
import '../models/release.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ReleaseDetailPage extends StatefulWidget {
  final Release release;

  const ReleaseDetailPage({Key? key, required this.release}) : super(key: key);

  @override
  State<ReleaseDetailPage> createState() => _ReleaseDetailPageState();
}

class _ReleaseDetailPageState extends State<ReleaseDetailPage> {
  late final Release release;
  late bool isRead;

  @override
  void initState() {
    super.initState();
    release = widget.release;
    _loadReadStatus();
  }

  void _loadReadStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final savedStatus = prefs.getBool('read_${release.title}');
    setState(() {
      isRead = savedStatus ?? release.isRead;
      release.isRead = isRead;
    });
  }

  void toggleReadStatus() async {
    setState(() {
      isRead = !isRead;
      release.isRead = isRead;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('read_${release.title}', isRead);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(release.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.network(
              release.coverUrl,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.book, size: 100),
            ),
            SizedBox(height: 16),
            Text(
              release.title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Release Date: ${release.releaseDate.year}-${release.releaseDate.month.toString().padLeft(2, '0')}-${release.releaseDate.day.toString().padLeft(2, '0')}',
            ),
            if (release.publisher != null) ...[
              SizedBox(height: 8),
              Text('Publisher: ${widget.release.publisher!}'),
            ],
            if (release.description != null) ...[
              SizedBox(height: 16),
              Text(release.description!),
            ],
            SizedBox(height: 16),
            Row(
              children: [
                Text('Read: ${isRead ? "Yes" : "No"}'),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: toggleReadStatus,
                  child: Text(isRead ? 'Mark Unread' : 'Mark Read'),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }
}