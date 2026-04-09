import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_allergocare/l10n/app_localizations.dart';

class NotificationsPage extends StatefulWidget {
  final List<dynamic> notifications;
  final Function(String) onMarkAsRead;
  final Function(Map<String, dynamic>) onNotificationTap;

  const NotificationsPage({
    super.key,
    required this.notifications,
    required this.onMarkAsRead,
    required this.onNotificationTap,
  });

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        title: Text(
          t.notifications,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: widget.notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    t.noNotifications,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: widget.notifications.length,
              itemBuilder: (context, index) {
                final notification = widget.notifications[index];
                final bool isRead = notification['lue'] ?? false;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isRead ? Colors.grey : Colors.blue,
                      child: Icon(
                        isRead ? Icons.notifications : Icons.notifications_active,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      notification['titre'] ?? t.notifications,
                      style: GoogleFonts.poppins(
                        fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['message'] ?? '',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          notification['date'] ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: !isRead
                        ? IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () {
                              widget.onNotificationTap(notification);
                              setState(() {
                                notification['lue'] = true;
                              });
                            },
                          )
                        : null,
                    onTap: () {
                      widget.onNotificationTap(notification);
                      setState(() {
                        notification['lue'] = true;
                      });
                    },
                  ),
                );
              },
            ),
    );
  }
}