import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hive/hive.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../models/reminder.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class AddReminderPage extends StatefulWidget {
  @override
  State<AddReminderPage> createState() => _AddReminderPageState();
}

class _AddReminderPageState extends State<AddReminderPage> {
  final TextEditingController titleController = TextEditingController();
  final FlutterSoundRecorder recorder = FlutterSoundRecorder();

  String? filePath;
  DateTime? selectedTime;
  bool isRecording = false;

  String repeatValue = "none";

  static const MethodChannel alarmChannel = MethodChannel("alarm_channel");

  @override
  void initState() {
    super.initState();
    recorder.openRecorder();
  }

  @override
  void dispose() {
    recorder.closeRecorder();
    titleController.dispose();
    super.dispose();
  }

  // ---------------------- COPY ASSET ----------------------
  Future<String> _copyAssetToFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);

    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/${assetPath.split('/').last}");

    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file.path;
  }

  // ---------------------- RECORD ----------------------
  Future<void> startRecording() async {
    if (!await Permission.microphone.request().isGranted) return;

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

  // ---------------------- FILE PICKER ----------------------
  Future<void> pickUserFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      setState(() => filePath = result.files.single.path!);
    }
  }

  // ---------------------- APP SOUNDS ----------------------
  Future<void> pickAppSound() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Select App Sound",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Divider(),
              ListTile(
                title: Text("Bell 1"),
                onTap: () => Navigator.pop(ctx, "assets/sounds/bell1.wav"),
              ),
              ListTile(
                title: Text("Bell 2"),
                onTap: () => Navigator.pop(ctx, "assets/sounds/bell2.wav"),
              ),
              ListTile(
                title: Text("Soft Alarm"),
                onTap: () => Navigator.pop(ctx, "assets/sounds/soft_alarm.wav"),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      final realFilePath = await _copyAssetToFile(selected);
      setState(() => filePath = realFilePath);
    }
  }

  // ---------------------- DATETIME PICKER ----------------------
  Future<void> pickDateTime() async {
    picker.DatePicker.showDateTimePicker(
      context,
      showTitleActions: true,
      minTime: DateTime.now(),
      maxTime: DateTime(2030),
      theme: picker.DatePickerTheme(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        itemStyle: TextStyle(
          fontSize: 20,
          color: Theme.of(context).colorScheme.onBackground,
        ),
        doneStyle: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      onConfirm: (dt) {
        setState(() => selectedTime = dt);
      },
    );
  }

  // ---------------------- SAVE ----------------------
  Future<void> saveReminder() async {
    if (titleController.text.isEmpty ||
        selectedTime == null ||
        filePath == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please complete all fields.")));
      return;
    }

    final box = Hive.box<Reminder>('reminders2');

    final reminder = Reminder(
      id: DateTime.now().millisecondsSinceEpoch,
      title: titleController.text,
      audioPath: filePath!,
      time: selectedTime!,
      repeat: repeatValue,
    );

    await box.add(reminder);

    try {
      await alarmChannel.invokeMethod("scheduleAlarm", {
        "timeMillis": selectedTime!.millisecondsSinceEpoch,
        "audioPath": filePath!,
        "title": titleController.text,
        "repeat": repeatValue,
      });
    } catch (e) {
      debugPrint("ERROR: $e");
    }

    Navigator.pop(context);
  }

  // ---------------------- UI ----------------------
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.primary,
        elevation: 0,
        title: Text("Add Reminder", style: TextStyle(color: scheme.onPrimary)),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(22),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              style: TextStyle(color: scheme.onSurface),
              decoration: InputDecoration(
                labelText: "Reminder Title",
                labelStyle: TextStyle(color: scheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            SizedBox(height: 25),

            // ---------------- DATE & TIME ----------------
            Card(
              color: scheme.surfaceVariant,
              child: ListTile(
                leading: Icon(Icons.access_time_filled, color: scheme.primary),
                title: Text(
                  selectedTime == null
                      ? "Select date & time"
                      : "${selectedTime!.year}-${selectedTime!.month}-${selectedTime!.day}  "
                            "${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(color: scheme.onSurface),
                ),
                onTap: pickDateTime,
              ),
            ),

            SizedBox(height: 25),

            // ---------------- REPEAT ----------------
            Card(
              color: scheme.surfaceVariant,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: DropdownButtonFormField<String>(
                  value: repeatValue,
                  dropdownColor: scheme.surfaceVariant,
                  style: TextStyle(color: scheme.onSurface),
                  items: const [
                    DropdownMenuItem(
                      value: "none",
                      child: Text("Do not repeat"),
                    ),
                    DropdownMenuItem(
                      value: "daily",
                      child: Text("Repeat daily"),
                    ),
                    DropdownMenuItem(
                      value: "weekly",
                      child: Text("Repeat weekly"),
                    ),
                  ],
                  onChanged: (v) => setState(() => repeatValue = v!),
                ),
              ),
            ),

            SizedBox(height: 40),

            // ---------------- AUDIO OPTIONS ----------------
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: pickAppSound,
                    child: _audioCard(
                      icon: Icons.music_note,
                      label: "App Sounds",
                      color: scheme.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        isRecording ? stopRecording() : startRecording(),
                    child: _audioCard(
                      icon: isRecording ? Icons.mic : Icons.mic_none,
                      label: "Record",
                      color: isRecording ? Colors.red : scheme.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: pickUserFile,
                    child: _audioCard(
                      icon: Icons.upload_file,
                      label: "Upload",
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),

            if (filePath != null) ...[
              SizedBox(height: 12),
              Text("Sound selected", style: TextStyle(color: scheme.primary)),
            ],

            SizedBox(height: 25),

            // ---------------- SAVE BUTTON ----------------
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveReminder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: scheme.primary,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  "Save Reminder",
                  style: TextStyle(color: scheme.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------- AUDIO CARD WIDGET ----------------------
  Widget _audioCard({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      height: 110,
      margin: EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 35, color: color),
          SizedBox(height: 6),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
