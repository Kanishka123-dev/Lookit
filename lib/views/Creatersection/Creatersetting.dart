import 'package:flutter/material.dart';

class Creatersetting extends StatefulWidget {
  const Creatersetting({Key? key}) : super(key: key);

  @override
  _CreatersettingState createState() => _CreatersettingState();
}

class _CreatersettingState extends State<Creatersetting> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text("My App"),
            floating: true,
            snap: true,
            pinned: false,
            backgroundColor: Colors.deepPurple,
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ListTile(
                  title: Text("Item $index"),
                );
              },
              childCount: 50,
            ),
          ),
        ],
      ),
    );
  }
}
