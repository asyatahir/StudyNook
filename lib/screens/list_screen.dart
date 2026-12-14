import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../services/booking_storage.dart';
import 'booking_form_screen.dart';
import 'detail_screen.dart';
import 'about_screen.dart';
import '../widgets/status_badge.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedRoom = 'All Rooms';

  String _selectedSort = 'Default';

  final List<String> _sortOptions = [
    'Default',
    'Date: Earliest First',
    'Date: Latest First',
    'Room: A to Z',
    'Room: Z to A',
  ];

  final List<Booking> _bookings = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    try {
      final bookings = await BookingStorage.load();
      if (!mounted) return;
      setState(() {
        _bookings.clear();
        _bookings.addAll(bookings);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadFailed = true;
      });
    }
  }

  Future<bool> _saveBookings(List<Booking> next) async {
    setState(() => _isSaving = true);
    try {
      await BookingStorage.save(next);
      if (!mounted) return false;
      setState(() {
        _bookings.clear();
        _bookings.addAll(next);
      });
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save bookings. Please try again.'),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  DateTime? _parseDate(String date) {
    const months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];
    final parts = date.trim().split(RegExp(r'\s+'));
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = months.indexOf(parts[1].toLowerCase()) + 1;
    final year = int.tryParse(parts[2]);
    if (day == null || month == 0 || year == null) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.day != day || parsed.month != month || parsed.year != year) {
      return null;
    }
    return parsed;
  }

  int _compareDates(Booking a, Booking b, {bool descending = false}) {
    final first = _parseDate(a.date);
    final second = _parseDate(b.date);
    if (first == null) return second == null ? 0 : 1;
    if (second == null) return -1;
    return descending ? second.compareTo(first) : first.compareTo(second);
  }

  List<Booking> get filteredBookings {
    final results = _bookings.where((booking) {
      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          booking.room.toLowerCase().contains(query) ||
          booking.date.toLowerCase().contains(query) ||
          booking.studentName.toLowerCase().contains(query) ||
          booking.matricNo.contains(query);

      final matchesRoom =
          _selectedRoom == 'All Rooms' || booking.room == _selectedRoom;

      return matchesSearch && matchesRoom;
    }).toList();

    switch (_selectedSort) {
      case 'Date: Earliest First':
        results.sort((a, b) => _compareDates(a, b));
        break;
      case 'Date: Latest First':
        results.sort((a, b) => _compareDates(a, b, descending: true));
        break;
      case 'Room: A to Z':
        results.sort(
          (a, b) => a.room.toLowerCase().compareTo(b.room.toLowerCase()),
        );
        break;
      case 'Room: Z to A':
        results.sort(
          (a, b) => b.room.toLowerCase().compareTo(a.room.toLowerCase()),
        );
        break;
    }
    return results;
  }

  Map<String, List<Booking>> get groupedBookings {
    final Map<String, List<Booking>> groups = {};

    for (final booking in filteredBookings) {
      groups.putIfAbsent(booking.room, () => []);
      groups[booking.room]!.add(booking);
    }

    return groups;
  }

  // E2: Sort menu
  void _showSort() {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Sort Bookings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              ..._sortOptions.map(
                (option) => ListTile(
                  title: Text(option),
                  trailing: _selectedSort == option
                      ? const Icon(Icons.check_circle, color: Color(0xFF27675D))
                      : null,
                  onTap: () {
                    setState(() => _selectedSort = option);
                    Navigator.pop(sheetContext);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilter() {
    final rooms = ['All Rooms', ..._bookings.map((b) => b.room).toSet()];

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
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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

  // Aliya's Detail Screen
  Future<void> _openDetail(Booking booking) async {
    bool editRequested = false;

    final cancelled = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (detailContext) => DetailScreen(
          booking: booking,
          onEdit: () {
            editRequested = true;
            Navigator.pop(detailContext);
          },
        ),
      ),
    );

    if (!mounted) return;

    if (cancelled == true) {
      if (!await _saveBookings(
            _bookings.where((b) => b.id != booking.id).toList(),
          ) ||
          !mounted) {
        return;
      }
      setState(() {
        if (_selectedRoom != 'All Rooms' &&
            !_bookings.any((b) => b.room == _selectedRoom)) {
          _selectedRoom = 'All Rooms';
        }
      });
    } else if (editRequested) {
      await _openEditBooking(booking);
    }
  }

  // Sundus's Add Booking Form
  Future<void> _openAddBooking() async {
    final result = await Navigator.push<Booking>(
      context,
      MaterialPageRoute(builder: (_) => BookingFormScreen(bookings: _bookings)),
    );

    if (result != null && mounted) {
      if (!await _saveBookings([..._bookings, result]) || !mounted) return;
      setState(() {
        _selectedRoom = 'All Rooms';
        _searchQuery = '';
        _searchController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking added successfully!')),
      );
    }
  }

  // Sundus's Edit Booking Form
  Future<void> _openEditBooking(Booking booking) async {
    final result = await Navigator.push<Booking>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            BookingFormScreen(booking: booking, bookings: _bookings),
      ),
    );

    if (result != null && mounted) {
      final next = _bookings
          .map((b) => b.id == booking.id ? result : b)
          .toList();
      if (!await _saveBookings(next) || !mounted) return;
      setState(() {
        _selectedRoom = 'All Rooms';
        _searchQuery = '';
        _searchController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking updated successfully!')),
      );
    }
  }

  // Nadia's About/Profile Screen
  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AboutScreen(bookings: _bookings)),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE0E7E5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _isSaving ? null : () => _openDetail(booking),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    const SizedBox(height: 10),
                    StatusBadge(booking: booking),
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
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 26, top: 3),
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
              const Icon(Icons.chevron_right, color: Colors.grey),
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
        actions: [
          IconButton(
            onPressed: _showSort,
            icon: const Icon(Icons.sort),
            tooltip: 'Sort Bookings',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadFailed
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load saved bookings.'),
                  TextButton(
                    onPressed: _loadBookings,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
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
                              borderRadius: BorderRadius.circular(12),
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
                            borderRadius: BorderRadius.circular(12),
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
                          _selectedSort == 'Default'
                              ? _selectedRoom
                              : '$_selectedRoom • $_selectedSort',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '${filteredBookings.length} bookings',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: groups.isEmpty
                      ? const Center(child: Text('No bookings found'))
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          children: groups.entries.map((entry) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  margin: const EdgeInsets.only(
                                    bottom: 10,
                                    top: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0EDE8),
                                    borderRadius: BorderRadius.circular(10),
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
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF27675D),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ...entry.value.map(_buildBookingCard),
                              ],
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading || _isSaving || _loadFailed
            ? null
            : _openAddBooking,
        backgroundColor: const Color(0xFF27675D),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF27675D),
        onTap: (index) {
          if (index == 1 && !_isLoading && !_isSaving && !_loadFailed) {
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
