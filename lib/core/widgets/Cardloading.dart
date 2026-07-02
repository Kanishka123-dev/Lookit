import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// ─────────────────────────────────────────────────────────────
// Drop-in shimmer that exactly mirrors your article card layout:
//
//  Row [ CircleAvatar | username | time | • | views ]  [ category | ⋮ ]
//  16/9 thumbnail
//  Title (2 lines)
//  Description (2 lines)
//  Row [ like/dislike pill | comment pill | share pill | social pill ]
// ─────────────────────────────────────────────────────────────

class ArticleCardShimmer extends StatelessWidget {
  const ArticleCardShimmer({super.key});

  // Call this to show a scrollable list of shimmer cards (e.g. while loading)
  static Widget list({int count = 4}) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      itemBuilder: (_, __) => const ArticleCardShimmer(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── ROW 1: avatar | name | time | • | views  ||  category | ⋮ ──
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Left flex=6
                Expanded(
                  flex: 6,
                  child: Row(
                    children: [
                      // CircleAvatar radius 15
                      _ShimmerBox(
                        width: 30,
                        height: 30,
                        borderRadius: 15,
                      ),
                      const SizedBox(width: 5),
                      // username ~70px
                      _ShimmerBox(width: 70, height: 10, borderRadius: 4),
                      const SizedBox(width: 5),
                      // time ~40px
                      _ShimmerBox(width: 40, height: 10, borderRadius: 4),
                      const SizedBox(width: 3),
                      // bullet dot
                      _ShimmerBox(width: 6, height: 6, borderRadius: 3),
                      const SizedBox(width: 3),
                      // "xx views" ~50px
                      _ShimmerBox(width: 50, height: 10, borderRadius: 4),
                    ],
                  ),
                ),
                // Right flex=4
                Expanded(
                  flex: 4,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Category badge pill
                      _ShimmerBox(width: 70, height: 22, borderRadius: 10),
                      const SizedBox(width: 6),
                      // more_vert icon placeholder
                      _ShimmerBox(width: 20, height: 20, borderRadius: 4),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // ── 16/9 THUMBNAIL ──
            AspectRatio(
              aspectRatio: 16 / 9,
              child: _ShimmerBox(
                width: double.infinity,
                height: double.infinity,
                borderRadius: 8,
              ),
            ),

            const SizedBox(height: 5),

            // ── TITLE: 2 lines ──
            _ShimmerBox(width: double.infinity, height: 15, borderRadius: 4),
            const SizedBox(height: 5),
            _ShimmerBox(
                width: MediaQuery.of(context).size.width * 0.65,
                height: 15,
                borderRadius: 4),

            const SizedBox(height: 5),

            // ── DESCRIPTION: 2 lines ──
            _ShimmerBox(width: double.infinity, height: 13, borderRadius: 4),
            const SizedBox(height: 4),
            _ShimmerBox(
                width: MediaQuery.of(context).size.width * 0.80,
                height: 13,
                borderRadius: 4),

            const SizedBox(height: 5),

            // ── ACTION ROW: like/dislike | comment | share | social ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Like + dislike pill (wider, has divider inside)
                _ShimmerBox(width: 90, height: 36, borderRadius: 30),

                const SizedBox(width: 5),

                // Comment pill
                _ShimmerBox(width: 70, height: 36, borderRadius: 30),

                const SizedBox(width: 5),

                // Share pill
                _ShimmerBox(width: 60, height: 36, borderRadius: 30),

                const SizedBox(width: 5),

                // Social pill (twitter + fb icons)
                _ShimmerBox(width: 72, height: 36, borderRadius: 30),
              ],
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Generic grey box used for every shimmer element
// ─────────────────────────────────────────────────────────────
class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
