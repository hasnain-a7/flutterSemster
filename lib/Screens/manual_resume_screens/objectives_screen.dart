import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/local_db.dart';

class ObjectiveScreen extends StatefulWidget {
  const ObjectiveScreen({super.key});

  @override
  _ObjectiveScreenState createState() => _ObjectiveScreenState();
}

class _ObjectiveScreenState extends State<ObjectiveScreen> {
  List<Map<String, dynamic>> _objectiveList = [];
  final TextEditingController _descriptionController = TextEditingController();
  int? userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndData();
  }

  Future<void> _loadUserIdAndData() async {
    final data = await LocalDatabase.getUser();
    if (data != null && data['id'] != null) {
      userId = data['id'];
      await _loadObjectives(userId!);
    }
  }

  Future<void> _loadObjectives(int userId) async {
    final entries = await LocalDatabase.getObjectives(userId);
    setState(() {
      _objectiveList = entries;
    });
  }

  void _addNewObjective() async {
    final description = _descriptionController.text.trim();

    if (description.isNotEmpty && userId != null) {
      await LocalDatabase.insertObjective({
        'user_id': userId,
        'description': description,
      });
      _descriptionController.clear();
      await _loadObjectives(userId!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Objective added successfully!',
              style: GoogleFonts.poppins()),
          backgroundColor: Colors.green.shade600,
        ),
      );
    }
  }

  Future<void> _deleteObjective(int objectiveId) async {
    if (userId != null) {
      await LocalDatabase.deleteObjective(userId!, objectiveId);
      await _loadObjectives(userId!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Objective deleted successfully!',
              style: GoogleFonts.poppins()),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Objectives', style: GoogleFonts.poppins()),
      //   centerTitle: true,
      // ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Objective Description",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: GoogleFonts.poppins(),
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addNewObjective,
                icon: Icon(Icons.add),
                label: Text("Add Objective", style: GoogleFonts.poppins()),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: _objectiveList.isEmpty
                  ? Center(
                      child: Text(
                        "No objectives added yet.",
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _objectiveList.length,
                      itemBuilder: (context, index) {
                        final objective = _objectiveList[index];
                        return Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              objective['description'],
                              style: GoogleFonts.poppins(),
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _deleteObjective(objective['id']),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
