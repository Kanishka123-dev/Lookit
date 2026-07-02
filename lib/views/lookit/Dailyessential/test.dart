

import 'dart:math';

import 'package:flutter/material.dart';

class CubePageView extends StatefulWidget {
  const CubePageView({super.key});

  @override
  State<CubePageView> createState() => _CubePageViewState();
}

class _CubePageViewState extends State<CubePageView> {
  final PageController _pageController = PageController();
  double _currentPage = 0.0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page ?? 0.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildPage(Colors.blue, 'Front Page'),
      _buildPage(Colors.green, 'Right Page'),
      _buildPage(Colors.red, 'Back Page'),
      _buildPage(Colors.orange, 'Left Page'),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        itemCount: pages.length,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final double delta = index - _currentPage;
          final double rotationY = delta * pi / 2; // 90° per page
          final double opacity = (1 - delta.abs()).clamp(0.0, 1.0);

          return Transform(
            alignment: delta > 0 ? Alignment.centerLeft : Alignment.centerRight,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateY(rotationY),
            child: Opacity(
              opacity: opacity,
              child: pages[index],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPage(Color color, String title) {
    return Center(
      child: Container(
        height: 300,
        width: 250,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
