import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/screens/bottom_nav_screen.dart';
import '/screens/bookings_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Map<String, dynamic>> slots = [
      {'slotName': 'Presidential Bay', 'status': 'Available', 'color': Colors.green},
      {'slotName': 'Downtown Express', 'status': 'Occupied', 'color': Colors.red},
      {'slotName': 'VIP Lane', 'status': 'Available', 'color': Colors.green},
      {'slotName': 'Eco Park', 'status': 'Occupied', 'color': Colors.red},
      {'slotName': 'Sunset Garage', 'status': 'Available', 'color': Colors.green},
      {'slotName': 'Main Gate Lot', 'status': 'Occupied', 'color': Colors.red},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 120,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  Icon(Icons.directions_car_filled_rounded, color: Colors.blue[700]),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                "Welcome to Spotly",
                style: GoogleFonts.poppins(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.blue[800],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              Text(
                "Find, book, and manage your parking with ease.",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Available Slots",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey[800],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView.builder(
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    return SlotCardWidget(
                      slotName: slot['slotName'],
                      status: slot['status'],
                      color: slot['color'],
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BottomNavScreen()),
                  );
                },
                icon: const Icon(Icons.local_parking_rounded),
                label: const Text("View Parking Slots"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  elevation: 4,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BookingsScreen()),
                  );
                },
                icon: const Icon(Icons.calendar_today_rounded),
                label: const Text("My Bookings"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[700],
                  side: BorderSide(color: Colors.blue[700]!),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),

              Text(
                "Spotly © 2025",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[500],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SlotCardWidget extends StatelessWidget {
  final String slotName;
  final String status;
  final Color color;

  const SlotCardWidget({
    super.key,
    required this.slotName,
    required this.status,
    required this.color,
  });

  void _showSlotDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final bool isAvailable = status.toLowerCase() == 'available';
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            slotName,
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          content: Text(
            isAvailable ? "This slot is available. Would you like to book it?" : "This slot is currently occupied.",
            style: GoogleFonts.poppins(),
          ),
          actions: [
            if (isAvailable)
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Booking confirmed for $slotName')),
                  );
                },
                child: const Text("Book Now"),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showSlotDialog(context),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(Icons.local_parking, color: color),
          title: Text(slotName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          subtitle: Text(status, style: GoogleFonts.poppins(color: Colors.grey[600])),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }
}
