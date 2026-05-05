import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/reminder.dart';

class EditReminderPage extends StatefulWidget {
  final Reminder reminder;
  final int index;

  EditReminderPage({required this.reminder, required this.index});

  @override
  State<EditReminderPage> createState() => _EditReminderPageState();
}

class _EditReminderPageState extends State<EditReminderPage> {
  final FlutterSoundRecorder recorder = FlutterSoundRecorder();
  final TextEditingController titleController = TextEditingController();

  String? filePath;
  DateTime? selectedTime;
  bool isRecording = false;

  @override
  void initState() {
    super.initState();
    recorder.openRecorder();

    titleController.text = widget.reminder.title;
    filePath = widget.reminder.audioPath;
    selectedTime = widget.reminder.time;
  }

  @override
  void dispose() {
    recorder.closeRecorder();
    super.dispose();
  }

  Future<void> startRecording() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = "${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.aac";

    await recorder.startRecorder(toFile: path);

    setState(() {
      filePath = path;
      isRecording = true;
    });
  }

  Future<void> stopRecording() async {
    await recorder.stopRecorder();
    setState(() => isRecording = false);
  }

  Future<void> pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedTime!,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedTime!),
    );
    if (time == null) return;

    setState(() {
      selectedTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> saveChanges() async {
    if (titleController.text.isEmpty || selectedTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please fill all fields")));
      return;
    }

    widget.reminder.title = titleController.text;
    widget.reminder.audioPath = filePath!;
    widget.reminder.time = selectedTime!;

    await widget.reminder.save();
    Navigator.pop(context);
  }

  // -------------------------
  // UI BUILDER FOR SOUND BOXES
  // -------------------------
  Widget _soundBox({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 110,
          margin: EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border.all(color: color, width: 1),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.18),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 34, color: color),
              SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warmPrimary = Color(0xFFE26A2C);

    return Scaffold(
      backgroundColor: scheme.background,
      appBar: AppBar(
        backgroundColor: warmPrimary,
        elevation: 0,
        title: Text(
          "Edit Reminder",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(22),
        child: Column(
          children: [
            // TITLE
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Reminder Title",
                labelStyle: TextStyle(color: warmPrimary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: warmPrimary, width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            SizedBox(height: 25),

            // DATE & TIME
            Card(
              color: scheme.surface,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(20),
                leading: Icon(
                  Icons.access_time_filled,
                  size: 36,
                  color: warmPrimary,
                ),
                title: Text(
                  selectedTime == null
                      ? "Pick date & time"
                      : "${selectedTime!.year}-${selectedTime!.month}-${selectedTime!.day}   "
                            "${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                  ),
                ),
                onTap: pickDateTime,
              ),
            ),

            SizedBox(height: 40),

            // SOUND OPTIONS
            Row(
              children: [
                // APP SOUNDS
                _soundBox(
                  icon: Icons.music_note,
                  label: "App Sounds",
                  color: warmPrimary,
                  onTap: () async {
                    final selected = await showModalBottomSheet<String>(
                      context: context,
                      backgroundColor: scheme.surface,
                      builder: (ctx) {
                        return Container(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Select App Sound",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              Divider(),
                              ListTile(
                                title: Text("Bell 1"),
                                onTap: () => Navigator.pop(
                                  ctx,
                                  "assets/sounds/bell1.wav",
                                ),
                              ),
                              ListTile(
                                title: Text("Bell 2"),
                                onTap: () => Navigator.pop(
                                  ctx,
                                  "assets/sounds/bell2.wav",
                                ),
                              ),
                              ListTile(
                                title: Text("Soft Alarm"),
                                onTap: () => Navigator.pop(
                                  ctx,
                                  "assets/sounds/soft_alarm.wav",
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );

                    if (selected != null) {
                      setState(() => filePath = selected);
                    }
                  },
                ),

                // RECORD
                _soundBox(
                  icon: isRecording ? Icons.mic : Icons.mic_none,
                  label: isRecording ? "Stop" : "Record",
                  color: isRecording ? Colors.red : warmPrimary,
                  onTap: () {
                    isRecording ? stopRecording() : startRecording();
                  },
                ),

                // UPLOAD
                _soundBox(
                  icon: Icons.upload_file,
                  label: "Upload",
                  color: warmPrimary,
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.audio,
                    );
                    if (result != null && result.files.single.path != null) {
                      setState(() {
                        filePath = result.files.single.path!;
                      });
                    }
                  },
                ),
              ],
            ),

            if (filePath != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  "Sound selected",
                  style: TextStyle(
                    color: warmPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            SizedBox(height: 30),

            // SAVE BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: warmPrimary,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  "Save Changes",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
