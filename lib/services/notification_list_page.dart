import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/services/Appnotifcationservice.dart';
import 'package:makkalcalendar/services/Notificationview.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../hive/app_notification.dart';

class NotificationListPage extends StatefulWidget {
  const NotificationListPage({super.key});

  @override
  State<NotificationListPage> createState() => _NotificationListPageState();
}

class _NotificationListPageState extends State<NotificationListPage> {
  bool _isLoading = true;
  String? _error;

  int? expandedId; // ✅ IMPORTANT

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // ---------------- API CALL ----------------
  Future<void> _loadNotifications() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final response = await http.get(
        Uri.parse('https://tnreaders.in/mobile/listNotifications'),
        headers: {'Accept': 'application/json'},
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        await AppNotificationService.saveFromApi(body['data']);
      } else {
        _error = 'Failed to load notifications';
      }
    } catch (e) {
      _error = 'Something went wrong';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          "Notifications",
          style: GoogleFonts.anekTamil(
              fontSize: 18,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _ErrorView(message: _error!, onRetry: _loadNotifications);
    }

    return ValueListenableBuilder(
      valueListenable: Hive.box<AppNotification>('notifications').listenable(),
      builder: (context, Box<AppNotification> box, _) {
        if (box.isEmpty) return const _EmptyView();

        final notifications = box.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return RefreshIndicator(
          onRefresh: _loadNotifications,
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final n = notifications[index];

              return NotificationTile(
                notification: n, // ✅ FIXED
                expanded: expandedId == n.id,
                onExpand: () {
                  setState(() {
                    expandedId = expandedId == n.id ? null : n.id;
                  });
                },
                onOpen: () {
                  debugPrint("Open notification ${n.id}");
                  // Navigator.push(...)
                },
              );
            },
          ),
        );
      },
    );
  }
}

class NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onOpen;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.expanded,
    required this.onExpand,
    required this.onOpen,
  });

  void _markAsRead() {
    if (!notification.isRead) {
      notification.isRead = true;
      notification.save();
    }
  }

  void showNotificationBottomSheet(
    BuildContext context,
    AppNotification notification,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag indicator
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Image
                  if (notification.image!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        notification.image!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Title
                  Text(
                    notification.title.trim().isEmpty
                        ? "Notification"
                        : notification.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Body
                  Text(
                    notification.description.trim().isEmpty
                        ? "No description available"
                        : notification.description,
                    style: const TextStyle(fontSize: 14),
                  ),

                  const SizedBox(height: 12),

                  // Time
                  Text(
                    _formatDate(notification.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Optional Action Button
                  const Text("View Details"),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return GestureDetector(
      onTap: () {
        onExpand();
        if (!expanded) _markAsRead();
      },
      // borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUnread ? AppColor.calenderprimay : AppColor.colorboxcolor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.colorbordercolor),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔴 ICON + UNREAD DOT
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor:
                          isUnread ? AppColor.colorwhite : Colors.grey,
                      child: const Icon(
                        Icons.notifications,
                        size: 18,
                        color: Colors.black,
                      ),
                    ),
                    if (isUnread)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          height: 8,
                          width: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 12),

                /// TEXT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: GoogleFonts.anekTamil(
                          fontSize: 16,
                          color: isUnread ? AppColor.colorwhite : Colors.black,
                          fontWeight:
                              isUnread ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.description,
                        maxLines: expanded ? null : 2,
                        overflow: expanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: GoogleFonts.anekTamil(
                            color:
                                isUnread ? AppColor.colorwhite : Colors.black,
                            fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        shortTimeAgoNoTilde(
                            notification.createdAt.toIso8601String()),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: isUnread ? AppColor.colorwhite : Colors.black,
                )
              ],
            ),

            /// 🔽 EXPANDED CONTENT
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              child: expanded
                  ? Column(
                      children: [
                        const SizedBox(height: 10),
                        if (notification.image != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              notification.image!,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                height: 160,
                                color: Colors.grey.shade300,
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 40,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  height: 160,
                                  color: Colors.grey.shade300,
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              },
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              _markAsRead();
                              onOpen();
                              navigatePush(
                                  context,
                                  NotificationDetailPage(
                                    id: notification.id,
                                  ));
                            },
                            child: const Text("View details"),
                          ),
                        )
                      ],
                    )
                  : const SizedBox.shrink(),
            )
          ],
        ),
      ),
    );
  }
}

String shortTimeAgoNoTilde(String date) {
  final Date = DateTime.tryParse(date);
  final formatted = timeago.format(Date!, locale: 'en_short');

  // remove any leading "~" and any leading whitespace
  return formatted.replaceFirst(RegExp(r'^[~\s]+'), '');
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No notifications available',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.year}';
}
