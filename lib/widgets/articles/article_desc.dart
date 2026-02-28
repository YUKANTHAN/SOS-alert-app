import 'package:flutter/material.dart';
import 'article_data.dart';

class ArticleDesc extends StatelessWidget {
  final int index;
  const ArticleDesc({Key? key, required this.index}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(articleTitle[index]),
        backgroundColor: Colors.pinkAccent,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(imageSliders[index]),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                articles[0][0], // Simplified for now as per source
                style: TextStyle(fontSize: 18),
              ),
            ),
             Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                articles[0][1], // Simplified for now
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
