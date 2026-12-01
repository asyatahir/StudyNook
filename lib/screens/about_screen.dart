import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../data/dummy_bookings.dart';

// Colours used across the app (same values as list_screen.dart).
const Color _primary = Color(0xFF27675D);
const Color _background = Color(0xFFF5F7F6);
const Color _border = Color(0xFFE0E7E5);
const Color _tint = Color(0xFFE0EDE8);

const String _appName = 'StudyNook';
const String _appVersion = '1.0.0';

// The signed-in student shown at the top of the profile.
// There is no login yet, so this is fixed for now.
const String _studentName = 'Nadia Erdeena';
const String _studentMatric = '2319226';
const String _studentKulliyyah = 'KICT';
const String _studentCampus = 'Gombak Campus';

class _TeamMember {
  final String name;
  final String matricNo;
  final String role;

  const _TeamMember({
    required this.name,
    required this.matricNo,
    required this.role,
  });
}

const List<_TeamMember> _team = [
  _TeamMember(
    name: '\'Aisyah Syazana Binti Mohd Tahir',
    matricNo: '2312372',
    role: 'List Screen & Booking model',
  ),
  _TeamMember(
    name: 'Sundus',
    matricNo: '2312638',
    role: 'Add/Edit Form & validation',
  ),
  _TeamMember(
    name: 'Aliya Nasuha Binti Shahrom Nizam',
    matricNo: '2315326',
    role: 'Detail Screen & cancel booking',
  ),
  _TeamMember(
    name: 'Nadia Erdeena Binti Roshaili',
    matricNo: '2319226',
    role: 'About/Profile Screen & weekly plan',
  ),
];

/// Turns a date like "9 Dec 2026" into a DateTime.
/// Returns null if the text is not in that format.
DateTime? _parseBookingDate(String text) {
  const months = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  };

  final parts = text.trim().split(' ');
  if (parts.length != 3 || parts[1].length < 3) return null;

  final day = int.tryParse(parts[0]);
  final month = months[parts[1].toLowerCase().substring(0, 3)];
  final year = int.tryParse(parts[2]);
  if (day == null || month == null || year == null) return null;

  return DateTime(year, month, day);
}

/// A booking is "past" once its date is before today.
bool _isPast(Booking booking) {
  final date = _parseBookingDate(booking.date);
  if (date == null) return false;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return date.isBefore(today);
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is coming soon')),
    );
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to manage your bookings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _primary),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out')),
      );
      Navigator.pop(context);
    }
  }

  void _openHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BookingHistoryScreen(),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: _tint,
            child: Text(
              'NE',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: _primary,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            _studentName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '$_studentMatric • Student • $_studentKulliyyah',
            style: TextStyle(color: Colors.grey),
          ),
          SizedBox(height: 2),
          Text(
            _studentCampus,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: _primary,
        ),
      ),
    );
  }

  Widget _buildSectionCard(List<Widget> children) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(const Divider(height: 1, color: _border));
      }
    }

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _border),
      ),
      child: Column(children: items),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color color = _primary,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color == _primary ? null : color,
        ),
      ),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildAppInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.meeting_room_outlined,
                  color: _primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _appName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Version $_appVersion',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Book the library\'s and KICT study rooms. '
            'A room cannot be double-booked.',
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.school_outlined, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'CSCI 4311 Mobile App Development • Group Thestrals',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamTile(_TeamMember member) {
    final initials = member.name
        .replaceAll('\'', '')
        .split(' ')
        .where((part) => part.isNotEmpty && part.toLowerCase() != 'binti')
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _tint,
        child: Text(
          initials,
          style: const TextStyle(
            color: _primary,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
      title: Text(
        member.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${member.matricNo} • ${member.role}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pastCount = dummyBookings.where(_isPast).length;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _buildProfileHeader(),

          _buildSectionTitle('Activity'),
          _buildSectionCard([
            _buildMenuTile(
              icon: Icons.calendar_month,
              title: 'My Bookings',
              subtitle: '${dummyBookings.length} bookings',
              onTap: () => Navigator.pop(context),
            ),
            _buildMenuTile(
              icon: Icons.history,
              title: 'Booking History',
              subtitle: '$pastCount past bookings',
              onTap: () => _openHistory(context),
            ),
          ]),

          _buildSectionTitle('Account'),
          _buildSectionCard([
            _buildMenuTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () => _showComingSoon(context, 'Settings'),
            ),
            _buildMenuTile(
              icon: Icons.logout,
              title: 'Log Out',
              color: Colors.red.shade700,
              onTap: () => _confirmLogOut(context),
            ),
          ]),

          _buildSectionTitle('About the App'),
          _buildAppInfo(),

          _buildSectionTitle('Team Thestrals'),
          _buildSectionCard(_team.map(_buildTeamTile).toList()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: _primary,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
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

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pastBookings = dummyBookings.where(_isPast).toList();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Booking History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: pastBookings.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No past bookings yet'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: pastBookings.map((booking) {
                return Card(
                  elevation: 0,
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: _border),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.meeting_room_outlined,
                      color: _primary,
                    ),
                    title: Text(
                      booking.room,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${booking.date} • ${booking.timeSlot}'),
                  ),
                );
              }).toList(),
            ),
    );
  }
}