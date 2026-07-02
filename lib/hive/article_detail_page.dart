// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:makkalcalendar/providers/home_provider.dart';

// class ArticleDetailview extends StatefulWidget {
//   final String postId;

//   const ArticleDetailview({
//     super.key,
//     required this.postId,
//   });

//   @override
//   State<ArticleDetailview> createState() => _ArticleDetailviewState();
// }

// class _ArticleDetailviewState extends State<ArticleDetailview> {
//   @override
//   void initState() {
//     super.initState();

//     // ✅ Call API ONCE safely
//     Future.microtask(() {
//       context.read<HomeProvider>().fetchPostDetails(widget.postId);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final homeProvider = context.watch<HomeProvider>();

//     // ---------------- LOADING ----------------
//     if (homeProvider.isArticleLoading) {
//       return const Scaffold(
//         body: Center(
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }

//     // ---------------- ERROR ----------------
//     if (homeProvider.articleError.isNotEmpty) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text("Article"),
//         ),
//         body: Center(
//           child: Text(
//             homeProvider.articleError,
//             style: const TextStyle(color: Colors.red),
//           ),
//         ),
//       );
//     }

//     final post = homeProvider.articleData;

//     // ---------------- EMPTY ----------------
//     if (post.id == null) {
//       return const Scaffold(
//         body: Center(
//           child: Text("No article data"),
//         ),
//       );
//     }

//     // ---------------- UI ----------------
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(post.title ?? "Article"),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // TITLE
//             Text(
//               post.title ?? "",
//               style: const TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),

//             const SizedBox(height: 12),

//             // META INFO
//             Row(
//               children: [
//                 const Icon(Icons.visibility, size: 16),
//                 const SizedBox(width: 4),
//                 Text("${post.viewsCount ?? 0} views"),
//               ],
//             ),

//             const SizedBox(height: 16),

//             // IMAGE (optional)
//             if (post.appThumbnail != null && post.webThumbnail!.isNotEmpty)
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: Image.network(
//                   post.appThumbnail!,
//                   fit: BoxFit.cover,
//                   errorBuilder: (_, __, ___) =>
//                       const Icon(Icons.image_not_supported),
//                 ),
//               ),

//             const SizedBox(height: 16),

//             // DESCRIPTION
//             Text(
//               post.description ?? "",
//               style: const TextStyle(fontSize: 16),
//             ),

//             const SizedBox(height: 30),

//             // ACTION BUTTONS
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () {
//                       Navigator.pop(context);
//                     },
//                     icon: const Icon(Icons.arrow_back),
//                     label: const Text("Back"),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     onPressed: () {
//                       // 🔔 add reminder / notification
//                       // open alarm page here
//                     },
//                     icon: const Icon(Icons.notifications_active),
//                     label: const Text("Notify Me"),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
