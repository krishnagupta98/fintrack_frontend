import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/notification_provider.dart';

class NotificationFeedScreen extends StatefulWidget {
  const NotificationFeedScreen({super.key});

  @override
  State<NotificationFeedScreen> createState() => _NotificationFeedScreenState();
}

class _NotificationFeedScreenState extends State<NotificationFeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'SENT':
        return Colors.green.shade700;
      case 'PENDING':
        return Colors.amber.shade800;
      case 'FAILED':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('System Alerts History'),
        centerTitle: true,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await provider.fetchNotifications();
              },
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 600),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: provider.notifications.isEmpty
                      ? ListView(
                          children: [
                            SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Text(
                                  'No background log data found.\nPull down to refresh status.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey, height: 1.5),
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          itemCount: provider.notifications.length,
                          itemBuilder: (context, index) {
                            final Map<String, dynamic> logItem = provider.notifications[index] is Map
                                ? provider.notifications[index] as Map<String, dynamic>
                                : {
                                    'message': provider.notifications[index].toString(),
                                    'status': 'UNKNOWN'
                                  };

                            final String message = logItem['message'] ?? 'No message body found';
                            final String status = logItem['status'] ?? 'UNKNOWN';

                            return Card(
                              color: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                // FIXED: Changed borderSide to side
                                side: BorderSide(color: Colors.grey.shade200),
                              ),
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: _getStatusColor(status).withAlpha(20),
                                    child: Icon(
                                      status.toUpperCase() == 'FAILED' 
                                          ? Icons.error_outline 
                                          : Icons.notifications_none,
                                      color: _getStatusColor(status),
                                    ),
                                  ),
                                  title: Text(
                                    message,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(status).withAlpha(25),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: _getStatusColor(status).withAlpha(90)),
                                    ),
                                    child: Text(
                                      status.toUpperCase(),
                                      style: TextStyle(
                                        color: _getStatusColor(status),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
    );
  }
}