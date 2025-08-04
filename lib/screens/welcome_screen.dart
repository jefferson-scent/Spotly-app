import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_database/firebase_database.dart';
import 'bookings_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref('slots');
  List<Map<String, dynamic>> slotList = [];

  @override
  void initState() {
    super.initState();
    dbRef.onValue.listen((event) {
      final List<Map<String, dynamic>> tempList = [];
      final data = event.snapshot.value;
      if (data is List) {
        for (var element in data) {
          if (element != null) {
            tempList.add(Map<String, dynamic>.from(element));
          }
        }
      }
      setState(() {
        slotList = tempList;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 120,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  Icon(Icons.directions_car_filled_rounded, color: theme.colorScheme.primary),
                ],
              ),
              const SizedBox(height: 20),

              // Welcome Text
              Text(
                "Welcome to Spotly",
                style: GoogleFonts.poppins(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              Text(
                "Find, book, and manage your parking with ease.",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: theme.textTheme.bodyMedium?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Available Slots Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Available Slots",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // SlotCard List
              Expanded(
                child: slotList.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: slotList.length,
                        itemBuilder: (context, index) {
                          final slot = slotList[index];
                          return SlotCardWidget(
                            slotId: slot['id'],
                            slotName: slot['name'],
                            isOccupied: slot['occupied'],
                          );
                        },
                      ),
              ),

              const SizedBox(height: 16),

              // My Bookings Button Only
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
                  foregroundColor: theme.colorScheme.primary,
                  side: BorderSide(color: theme.colorScheme.primary),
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
                  color: theme.textTheme.bodySmall?.color,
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
  final String slotId;
  final String slotName;
  final bool isOccupied;

  const SlotCardWidget({
    super.key,
    required this.slotId,
    required this.slotName,
    required this.isOccupied,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color cardColor = isOccupied ? Colors.red[100]! : Colors.green[100]!;
    final Color iconColor = isOccupied ? Colors.red[700]! : Colors.green[700]!;
    final String statusText = isOccupied ? 'Occupied' : 'Available';

    return InkWell(
      onTap: () {
        if (!isOccupied) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('Book $slotName'),
              content: const Text('Do you want to book this slot?'),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                  ),
                  child: const Text('Book Now'),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await FirebaseDatabase.instance
                        .ref('slots')
                        .get()
                        .then((snapshot) {
                      final List slots = snapshot.value as List;
                      final index = slots.indexWhere((slot) => slot['id'] == slotId);
                      if (index != -1) {
                        slots[index]['occupied'] = true;
                        FirebaseDatabase.instance.ref('slots').set(slots);
                      }
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$slotName has been booked!')),
                    );
                  },
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('This slot is currently occupied.')),
          );
        }
      },
      child: Card(
        color: cardColor,
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(
            Icons.local_parking,
            size: 32,
            color: iconColor,
          ),
          title: Text(
            slotName,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          subtitle: Row(
            children: [
              Icon(
                isOccupied ? Icons.block : Icons.check_circle,
                color: iconColor,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                statusText,
                style: GoogleFonts.poppins(
                  color: theme.textTheme.bodyMedium?.color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }
}
