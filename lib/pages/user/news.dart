import 'package:flutter/material.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  @override
  Widget build(BuildContext context) {
    /*
    return Scaffold(
      body: Column(
        children: [
          // List names
          Container(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: listNames.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 100,
                  alignment: Alignment.center,
                  child: Text(listNames[index]),
                );
              },
            ),
          ),
          // PageView for swiping between lists
          Expanded(
            child: PageView(
              children: [
                // First list
                ListView(
                  children: [
                    ListTile(title: Text('User 1')),
                    ListTile(title: Text('User 2')),
                    // Add more list items here
                  ],
                ),
                // Second list
                ListView(
                  children: [
                    ListTile(title: Text('User A')),
                    ListTile(title: Text('User B')),
                    // Add more list items here
                  ],
                ),
                // Add more lists as needed
              ],
            ),
          ),
        ],
      ),
    );*/
  }
}