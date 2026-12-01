
import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../data/dummy_bookings.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';
  String _selectedRoom = 'All Rooms';

  final List<Booking> _bookings = [...dummyBookings];

  List<Booking> get filteredBookings {
    return _bookings.where((booking) {
      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          booking.room.toLowerCase().contains(query) ||
          booking.date.toLowerCase().contains(query) ||
          booking.studentName.toLowerCase().contains(query) ||
          booking.matricNo.contains(query);

      final matchesRoom =
          _selectedRoom == 'All Rooms' ||
          booking.room == _selectedRoom;

      return matchesSearch && matchesRoom;
    }).toList();
  }

  Map<String, List<Booking>> get groupedBookings {
    final Map<String, List<Booking>> groups = {};

    for (final booking in filteredBookings) {
      groups.putIfAbsent(booking.room, () => []);
      groups[booking.room]!.add(booking);
    }

    return groups;
  }

  void _showFilter() {
    final rooms = [
      'All Rooms',
      ..._bookings.map((b) => b.room).toSet(),
    ];

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Filter by Room',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...rooms.map(
                  (room) => ListTile(
                    title: Text(room),
                    trailing: _selectedRoom == room
                        ? const Icon(Icons.check_circle)
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedRoom = room;
                      });
                      Navigator.pop(sheetContext);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDetail(Booking booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Booking Details'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Room: ${booking.room}'),
                Text('Date: ${booking.date}'),
                Text('Time: ${booking.timeSlot}'),
                Text('Student: ${booking.studentName}'),
                Text('Matric No: ${booking.matricNo}'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openAddBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Add Booking'),
          ),
          body: const Center(
            child: Text('Booking Form Screen'),
          ),
        ),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('About / Profile'),
          ),
          body: const Center(
            child: Text('Room Booking App'),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: Color(0xFFE0E7E5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openDetail(booking),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: Color(0xFF27675D),
                        ),
                        const SizedBox(width: 8),
                        Text(booking.date),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 17,
                          color: Color(0xFF27675D),
                        ),
                        const SizedBox(width: 8),
                        Text(booking.timeSlot),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 18,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            booking.studentName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 26,
                        top: 3,
                      ),
                      child: Text(
                        booking.matricNo,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = groupedBookings;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF27675D),
        foregroundColor: Colors.white,
        title: const Text(
          'Room Booking',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search bookings...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: _showFilter,
                  icon: const Icon(Icons.filter_list),
                  label: const Text('Filter'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedRoom,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${filteredBookings.length} bookings',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: groups.isEmpty
                ? const Center(
                    child: Text('No bookings found'),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      16, 12, 16, 90,
                    ),
                    children: groups.entries.map((entry) {
                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding:
                                const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(
                              bottom: 10,
                              top: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0EDE8),
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.meeting_room_outlined,
                                  color: Color(0xFF27675D),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${entry.key} (${entry.value.length})',
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                      color: Color(0xFF27675D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...entry.value.map(
                            _buildBookingCard,
                          ),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddBooking,
        backgroundColor: const Color(0xFF27675D),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF27675D),
        onTap: (index) {
          if (index == 1) {
            _openProfile();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
