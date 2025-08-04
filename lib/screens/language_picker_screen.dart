import 'package:flutter/material.dart';

class LanguagePickerScreen extends StatelessWidget {
  const LanguagePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> languages = [
      {'name': 'English', 'code': 'en'},
      {'name': 'Swahili', 'code': 'sw'},
      {'name': 'French', 'code': 'fr'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Select Language')),
      body: ListView.builder(
        itemCount: languages.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.language),
            title: Text(languages[index]['name']!),
            onTap: () {
              // Store language code in preferences and rebuild app
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${languages[index]['name']} selected")),
              );
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}
