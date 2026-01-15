import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String apiKey =
      'AIzaSyCowfZ1_uoRF2SM8bR0lfBp4mDyRJPxRKk';  // Replace with real key
  final String apiUrl =
      'https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$apiKey';

  Future<Map<String, dynamic>> generateResume({
    required String name,
    required String email,
    required String contact,
    required String address,
    required String jobTitle,
    required String field,
    required String profession,
    required List<Map<String, String>> educationList,
    required List<Map<String, String>> experienceList,
  }) async {
    String educationDetails = educationList.map((edu) {
      return 'Degree: ${edu['degree']}, Institute: ${edu['institute']}, Year: ${edu['year']}';
    }).join('\n');

    String experienceDetails = experienceList.map((exp) {
      return 'Company: ${exp['company']}, Position: ${exp['position']}, Year: ${exp['year']}';
    }).join('\n');

    final prompt = '''
Hi, I am a $profession. I want a job as a $jobTitle.
My name is $name, email is $email, contact is $contact, and I live in $address.
My field is $field.

Here are my education details:
$educationDetails

Here are my work experience details:
$experienceDetails

Please generate a *ATS OPTIMIZED* resume in **pure JSON** format like below:

{
  "name": "$name",
  "position": "$jobTitle",
  "contactInformation": "$contact",
  "email": "$email",
  "address": "$address",
  "objective": "...",
  "education": [
    {
      "institute": "...",
      "degree": "...",
      "year": "2018-2020"
    }
  ],
  "workExperience": [
    {
      "company": "...",
      "position": "...",
      "description": "description abou the position responsibilites \n ... \n",
      "keyAchievements": "key achievement no 1. \n Key achievement no 2 \n key achievement no 3",
      "year": "2020-2021"
    }
  ],
  "skills": [
    {
      "title": "Technical Skills",
      "skills": ["...", "..."]
    },
    {
      "title": "Soft Skills",
      "skills": ["...", "..."]
    },
    {
      "title": "Additional Skills",
      "skills": ["...", "..."]
    }
  ],
  {
  "projects":[
    "title":"create project title according to one work experience",
    "description":"projects description",
    ]
  }
}

❗Only return valid JSON with all fields filled. Do not include any explanation or text outside the JSON.
''';

    final body = jsonEncode({
      "contents": [
        {
          "parts": [
            {"text": prompt}
          ]
        }
      ]
    });

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final rawText = decoded['candidates'][0]['content']['parts'][0]['text'];

      final jsonString =
          rawText.replaceAll('```json', '').replaceAll('```', '').trim();

      return jsonDecode(jsonString);
    } else {
      throw Exception("Failed to generate resume: ${response.body}");
    }
  }
}
