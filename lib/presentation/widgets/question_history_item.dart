import 'package:flutter/material.dart';

class QuestionHistoryItem extends StatelessWidget {
  final String question;
  final VoidCallback? onTap;
  
  const QuestionHistoryItem({
    Key? key,
    required this.question,
    this.onTap,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(
          Icons.question_answer,
          color: Theme.of(context).primaryColor,
        ),
        title: Text(
          question.length > 50
              ? '${question.substring(0, 50)}...'
              : question,
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Cliquez pour revoir la réponse',
          style: TextStyle(fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}