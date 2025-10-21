import 'package:examflutter/widgets/comment_widget.dart';
import 'package:flutter/material.dart';

class LiveScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Match Banner Image
            Image.asset(
              'assets/1.png', // Path to your match banner image
              fit: BoxFit.cover,
              width: double.infinity,
              height: 200,
            ),
            // Live Match Title
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Live Match Comments (1458)',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            // List of Comments
            CommentItem(
              username: 'User1',
              comment:
                  'Yes because he has 9 gears, Where champs got 13 from is unclear',
              userPhoto: 'assets/user1.png', // Path to user profile photo
            ),
            CommentItem(
              username: 'User2',
              comment:
                  'Perhaps in all tournament, but even if so, it is not mentioned anywhere',
              userPhoto: 'assets/user1.png', // Path to user profile photo
            ),
            CommentItem(
              username: 'User3',
              comment: 'You can make sure if you look at the standings',
              userPhoto: 'assets/user2.png', // Path to user profile photo
            ),
            CommentItem(
              username: 'User4',
              comment:
                  'Yes our people also ran to vote for cloud, as for me everything is good here',
              userPhoto: 'assets/user3.png', // Path to user profile photo
            ),
            CommentItem(
              username: 'User5',
              comment:
                  'Although Iysove certainly changed Everything was in the hands of Dnipro, But how Manchester united turned everything over in a champion way in 20 minutes. This is the end of the championship. What heat',
              userPhoto: 'assets/user4.png', // Path to user profile photo
            ),
          ],
        ),
      ),
    );
  }
}
