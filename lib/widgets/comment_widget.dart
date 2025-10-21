import 'package:flutter/material.dart';

class CommentItem extends StatelessWidget {
  final String username;
  final String comment;
  final String userPhoto;

  CommentItem({
    required this.username,
    required this.comment,
    required this.userPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Photo
            CircleAvatar(
              backgroundImage: AssetImage(userPhoto), // Load user photo
              radius: 20,
            ),
            SizedBox(width: 10),
            // Username and Comment
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4.0),
                  Text(comment),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
