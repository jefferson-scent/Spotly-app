import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final DatabaseReference bookingRef = FirebaseDatabase.instance.ref('realtime_booking');
    final DatabaseReference slotsRef = FirebaseDatabase.instance.ref('slots');

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Bookings"),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: bookingRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return Center(
              child: Text(
                "No bookings yet.",
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
              ),
            );
          }

          final Map<dynamic, dynamic> bookingsMap =
              snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

          final userBookings = bookingsMap.entries
              .where((entry) => entry.value['user_id'] == user?.uid)
              .toList();

          if (userBookings.isEmpty) {
            return Center(
              child: Text(
                "You haven't booked any slots yet.",
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: userBookings.length,
            itemBuilder: (context, index) {
              final booking = userBookings[index].value;
              final bookingKey = userBookings[index].key;
              final lot = booking['slot_name'] ?? 'Unknown Lot';
              final date = booking['booked_at'] ?? 'No Date';
              final status = booking['status'] ?? 'Pending';
              final isCompleted = status.toLowerCase() == 'completed';
              final slotId = booking['slot_id'] ?? '';

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: isCompleted
                      ? const LinearGradient(colors: [Color(0xFFDFF5E1), Color(0xFFE8FCEB)])
                      : const LinearGradient(colors: [Color(0xFFFFF5E6), Color(0xFFFFFAF0)]),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lot,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          shadows: const [
                            Shadow(color: Colors.white, offset: Offset(0.5, 0.5))
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Date: $date",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCompleted ? Colors.green[100] : Colors.orange[100],
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          status,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: isCompleted ? Colors.green[700] : Colors.orange[800],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Action Button (Cancel or Delete)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          icon: Icon(isCompleted ? Icons.delete : Icons.cancel),
                          label: Text(isCompleted ? 'Delete' : 'Cancel'),
                          onPressed: () async {
                            final confirm = await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(isCompleted ? "Delete Booking" : "Cancel Booking"),
                                content: Text(isCompleted
                                    ? "Do you want to delete this completed booking?"
                                    : "Do you want to cancel this booking?"),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text("No"),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text("Yes"),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await bookingRef.child(bookingKey).remove();

                              // Free the slot if not completed
                              if (!isCompleted && slotId.isNotEmpty) {
                                final slotsSnapshot = await slotsRef.get();
                                if (slotsSnapshot.value is List) {
                                  List slots = List.from(slotsSnapshot.value as List);
                                  int index = slots.indexWhere((e) => e['id'] == slotId);
                                  if (index != -1) {
                                    slots[index]['occupied'] = false;
                                    await slotsRef.set(slots);
                                  }
                                }
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      isCompleted ? "Booking deleted." : "Booking cancelled."),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
