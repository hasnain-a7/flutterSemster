import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/local_db.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  _SkillsScreenState createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  List<Map<String, dynamic>> _skillsList = [];
  final TextEditingController _skillController = TextEditingController();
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
      await _loadSkills(userId!);
    }
  }

  Future<void> _loadSkills(int userId) async {
    final entries = await LocalDatabase.getSkills(userId);
    setState(() {
      _skillsList = entries;
    });
  }

  void _addNewSkill() async {
    final skillName = _skillController.text.trim();
    if (skillName.isNotEmpty && userId != null) {
      await LocalDatabase.insertSkill({
        'user_id': userId,
        'skill_name': skillName,
      });
      _skillController.clear();
      await _loadSkills(userId!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Skill added successfully!', style: GoogleFonts.poppins()),
          backgroundColor: Colors.green.shade600,
        ),
      );
    }
  }

  Future<void> _deleteSkill(int skillId) async {
    if (userId != null) {
      await LocalDatabase.deleteSkill(userId!, skillId);
      await _loadSkills(userId!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Skill deleted successfully!', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Skills', style: GoogleFonts.poppins()),
      //   centerTitle: true,
      // ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _skillController,
              decoration: InputDecoration(
                labelText: "Enter Skill",
                hintText: "e.g., Flutter, Java, Python",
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
                onPressed: _addNewSkill,
                icon: Icon(Icons.add),
                label: Text("Add Skill", style: GoogleFonts.poppins()),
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
              child: _skillsList.isEmpty
                  ? Center(
                      child: Text(
                        "No skills added yet.",
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _skillsList.length,
                      itemBuilder: (context, index) {
                        final skill = _skillsList[index];
                        return Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              skill['skill_name'],
                              style: GoogleFonts.poppins(fontSize: 16),
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteSkill(skill['id']),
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
