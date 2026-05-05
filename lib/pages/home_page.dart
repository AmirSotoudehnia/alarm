import 'dart:io';
import 'package:remindi/pages/edit_reminder_page.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/reminder.dart';
import 'add_reminder_page.dart';
import 'package:flutter_sound/flutter_sound.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  HomePage({required this.isDarkMode, required this.onToggleTheme});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final reminders = Hive.box<Reminder>('reminders2');
  final FlutterSoundPlayer _player = FlutterSoundPlayer();

  bool _playerReady = false;
  int? currentlyPlayingIndex;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    await _player.openPlayer();
    setState(() => _playerReady = true);
  }

  @override
  void dispose() {
    _player.closePlayer();
    super.dispose();
  }

  Future<void> _playAudio(String path, int index) async {
    if (!_playerReady) return;

    if (!File(path).existsSync()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Audio file not found")));
      return;
    }

    if (currentlyPlayingIndex == index) {
      await _player.stopPlayer();
      setState(() => currentlyPlayingIndex = null);
      return;
    }

    if (_player.isPlaying) {
      await _player.stopPlayer();
    }

    await _player.startPlayer(
      fromURI: path,
      codec: Codec.defaultCodec,
      whenFinished: () {
        setState(() => currentlyPlayingIndex = null);
      },
    );

    setState(() => currentlyPlayingIndex = index);
  }

  Future<void> _stopAudio() async {
    await _player.stopPlayer();
    setState(() => currentlyPlayingIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final warmPrimary = Color(0xFFE26A2C);
    final warmSecondary = Color(0xFFF7A072);
    final warmLight = Color(0xFFFFF1E6);

    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black : warmLight,

      appBar: AppBar(
        backgroundColor: warmPrimary,
        elevation: 0,
        title: Text(
          "Voice Reminders",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: .5,
          ),
        ),
        centerTitle: true,

        // -------------------------
        // دکمه تغییر تم
        // -------------------------
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.wb_sunny : Icons.nights_stay,
              color: Colors.white,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: warmPrimary,
        child: Icon(Icons.add, size: 28, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddReminderPage()),
          );
        },
      ),

      body: ValueListenableBuilder(
        valueListenable: reminders.listenable(),
        builder: (context, box, child) {
          if (box.isEmpty) {
            return Center(
              child: Text(
                "No reminders yet",
                style: TextStyle(
                  fontSize: 18,
                  color: widget.isDarkMode ? Colors.white70 : Colors.grey[700],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final r = box.getAt(index)!;

              return Container(
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isDarkMode
                          ? Colors.black26
                          : Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 20,
                  ),

                  leading: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: warmSecondary.withOpacity(
                        widget.isDarkMode ? 0.2 : 0.3,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.alarm, color: warmPrimary, size: 28),
                  ),

                  title: Text(
                    r.title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: widget.isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),

                  subtitle: Text(
                    "${r.time.year}-${r.time.month}-${r.time.day}   "
                    "${r.time.hour.toString().padLeft(2, '0')}:${r.time.minute.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      color: widget.isDarkMode
                          ? Colors.white60
                          : Colors.grey[600],
                    ),
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          currentlyPlayingIndex == index
                              ? Icons.stop_circle
                              : Icons.play_arrow,
                          color: warmPrimary,
                          size: 32,
                        ),
                        onPressed: () {
                          _playAudio(r.audioPath, index);
                        },
                      ),

                      IconButton(
                        icon: Icon(
                          Icons.edit,
                          color: Colors.blueAccent,
                          size: 26,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditReminderPage(reminder: r, index: index),
                            ),
                          );
                        },
                      ),

                      IconButton(
                        icon: Icon(
                          Icons.delete,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                        onPressed: () => box.deleteAt(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
