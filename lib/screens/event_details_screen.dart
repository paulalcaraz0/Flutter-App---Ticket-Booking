import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:qr_flutter/qr_flutter.dart';

class EventDetailsPage extends StatefulWidget {
  final String eventName;
  final DateTime eventDate;
  final TimeOfDay eventTime;
  final String attendeeName;
  final String attendeeEmail;

  EventDetailsPage({
    required this.eventName,
    required this.eventDate,
    required this.eventTime,
    required this.attendeeName,
    required this.attendeeEmail,
  });

  @override
  _EventDetailsPageState createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
  late AnimationController _qrAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _qrScaleAnimation;

  bool isDarkMode = false;
  bool _isBookmarked = false;
  bool _showQRCode = false;
  String _registrationId = '';
  String _qrData = '';

  @override
  void initState() {
    super.initState();
    _generateRegistrationData();

    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _qrAnimationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut)
    );

    _slideAnimation = Tween<double>(begin: -30.0, end: 0.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)
    );

    _qrScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _qrAnimationController, curve: Curves.elasticOut)
    );

    _animationController.forward();
    _fabAnimationController.forward();
  }

  void _generateRegistrationData() {
    // Generate unique registration ID
    _registrationId = 'EVT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // Format time without using context
    final timeString = '${widget.eventTime.hour.toString().padLeft(2, '0')}:${widget.eventTime.minute.toString().padLeft(2, '0')}';

    _qrData = '''
EVENT TICKET
Registration ID: $_registrationId
Event: ${widget.eventName}
Name: ${widget.attendeeName}
Date: ${DateFormat('MMM dd, yyyy').format(widget.eventDate)}
Time: $timeString
  '''.trim();
  }

  String _generateVerificationCode() {
    // Generate a simple verification code based on registration data
    final combined = '${widget.attendeeName}${widget.eventName}${widget.eventDate}';
    return combined.hashCode.abs().toString().substring(0, 6);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabAnimationController.dispose();
    _qrAnimationController.dispose();
    super.dispose();
  }

  void _toggleDarkMode() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
    HapticFeedback.mediumImpact();
  }

  void _toggleBookmark() {
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
    HapticFeedback.selectionClick();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: Colors.white),
            SizedBox(width: 12),
            Text(_isBookmarked ? 'Event bookmarked!' : 'Bookmark removed'),
          ],
        ),
        backgroundColor: _isBookmarked ? Colors.orange : Colors.grey,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

// 1️⃣ State variable


// Instead of _showQRCode
  void _displayQRCode() {
    setState(() {
      _showQRCode = true;
    });
    _qrAnimationController.forward();
    HapticFeedback.mediumImpact();
  }



  void _hideQRCode() {
    _qrAnimationController.reverse().then((_) {
      setState(() {
        _showQRCode = false;
      });
    });
  }

  void _saveQRCode() {
    // In a real app, you would save the QR code image to gallery
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.download_done, color: Colors.white),
            SizedBox(width: 12),
            Text('QR Code saved to gallery!'),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _shareQRCode() {
    // In a real app, you would share the QR code
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.share, color: Colors.white),
            SizedBox(width: 12),
            Text('QR Code shared successfully!'),
          ],
        ),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventImages = {
      'Tech Conference 2025': 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
      'Music Festival Summer': 'https://images.unsplash.com/photo-1493676304819-0d7a8d026dcf?w=800',
      'Sports Championship': 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=800',
      'Art & Culture Expo': 'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=800',
      'Food & Wine Festival': 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800'
    };

    final eventDescriptions = {
      'Tech Conference 2025': 'Join industry leaders and innovators for a full day of cutting-edge technology presentations, networking opportunities, and hands-on workshops. Discover the latest trends in AI, blockchain, and digital transformation.',
      'Music Festival Summer': 'Experience three days of incredible live music featuring top international and local artists across multiple stages. Enjoy food trucks, art installations, and unforgettable performances under the summer sky.',
      'Sports Championship': 'Witness the ultimate athletic competition as top teams and athletes compete for the championship title. Experience the thrill of victory and the excitement of world-class sporting excellence.',
      'Art & Culture Expo': 'Immerse yourself in a celebration of creativity and cultural diversity. Explore exhibitions, interactive installations, live performances, and workshops showcasing artists from around the world.',
      'Food & Wine Festival': 'Indulge in a culinary journey featuring renowned chefs, wine tastings, cooking demonstrations, and gourmet food vendors. Discover new flavors and culinary traditions from different cultures.'
    };

    return Theme(
      data: isDarkMode
          ? ThemeData.dark().copyWith(
        primaryColor: Color(0xFF7B68EE),
        cardColor: Color(0xFF2C2C2E),
        scaffoldBackgroundColor: Color(0xFF1C1C1E),
      )
          : ThemeData.light().copyWith(
        primaryColor: Color(0xFF6A5ACD),
        cardColor: Colors.white,
        scaffoldBackgroundColor: Color(0xFFF8F9FA),
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 0.3, 0.7, 1.0],
                  colors: isDarkMode
                      ? [
                    Color(0xFF1a1a2e),
                    Color(0xFF16213e),
                    Color(0xFF0f3460),
                    Color(0xFF533483),
                  ]
                      : [
                    Color(0xFFE8EAF6),
                    Color(0xFFE1BEE7),
                    Color(0xFFF3E5F5),
                    Color(0xFFFCE4EC),
                  ],
                ),
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: CustomScrollView(
                  physics: BouncingScrollPhysics(),
                  slivers: [
                    _buildEnhancedAppBar(eventImages),
                    SliverToBoxAdapter(
                      child: Transform.translate(
                        offset: Offset(0, _slideAnimation.value),
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildQRCodeCard(),
                              SizedBox(height: 20),
                              _buildEventInfoCard(),
                              SizedBox(height: 20),
                              _buildAttendeeCard(),
                              SizedBox(height: 20),
                              _buildDescriptionCard(eventDescriptions[widget.eventName] ?? ''),
                              SizedBox(height: 20),
                              _buildLocationCard(),
                              SizedBox(height: 20),
                              _buildActionButtons(),
                              SizedBox(height: 100), // Space for FAB
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showQRCode) _buildQRCodeOverlay(),
          ],
        ),
        floatingActionButton: ScaleTransition(
          scale: _fabAnimationController,
          child: FloatingActionButton.extended(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.share, color: Colors.white),
                      SizedBox(width: 12),
                      Text('Event shared successfully!'),
                    ],
                  ),
                  backgroundColor: Colors.blue,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: EdgeInsets.all(16),
                ),
              );
              HapticFeedback.mediumImpact();
            },
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            icon: Icon(Icons.share_rounded),
            label: Text('Share Event', style: TextStyle(fontWeight: FontWeight.bold)),
            elevation: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildQRCodeCard() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
              Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
            ],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.green.shade400,
                        Colors.green.shade600,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.qr_code_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Event Ticket',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.grey.shade800,
                        ),
                      ),
                      Text(
                        'Show this QR code at the event entrance',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _displayQRCode,
                    icon: Icon(Icons.qr_code_scanner_rounded),
                    label: Text('Show QR Code', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade500,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      shadowColor: Colors.green.shade500.withOpacity(0.4),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade500, width: 2),
                  ),
                  child: IconButton(
                    onPressed: _saveQRCode,
                    icon: Icon(Icons.download_rounded),
                    color: Colors.green.shade500,
                    iconSize: 24,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.withOpacity(0.1),
                    Colors.green.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_rounded, color: Colors.green.shade500, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Registration Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _buildRegistrationDetail('Registration ID', _registrationId),
                  _buildRegistrationDetail('Verification Code', _generateVerificationCode()),
                  _buildRegistrationDetail('Status', 'Confirmed'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationDetail(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCodeOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: ScaleTransition(
          scale: _qrScaleAnimation,
          child: Container(
            margin: EdgeInsets.all(40),
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  offset: Offset(0, 15),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Event Entry Ticket',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    IconButton(
                      onPressed: _hideQRCode,
                      icon: Icon(Icons.close_rounded),
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: QrImageView(
                    data: _qrData,
                    version: QrVersions.auto,
                    size: 200.0,
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.white,
                    errorStateBuilder: (cxt, err) {
                      return Container(
                        child: Center(
                          child: Text(
                            "Something went wrong!",
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  widget.eventName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  '${widget.attendeeName}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  'Registration ID: $_registrationId',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saveQRCode,
                        icon: Icon(Icons.download_rounded),
                        label: Text('Save'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue.shade600,
                          side: BorderSide(color: Colors.blue.shade600),
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _shareQRCode,
                        icon: Icon(Icons.share_rounded),
                        label: Text('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  'Show this QR code to event staff for quick entry',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Keep all other existing methods from the original file
  Widget _buildEnhancedAppBar(Map<String, String> eventImages) {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: _buildGlassmorphicButton(
        icon: Icons.arrow_back_rounded,
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        _buildGlassmorphicButton(
          icon: _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          onPressed: _toggleBookmark,
        ),
        SizedBox(width: 8),
        _buildGlassmorphicButton(
          icon: isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onPressed: _toggleDarkMode,
        ),
        SizedBox(width: 16),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Text(
            widget.eventName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              shadows: [
                Shadow(color: Colors.black54, blurRadius: 4),
              ],
            ),
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              eventImages[widget.eventName] ?? eventImages['Tech Conference 2025']!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event, size: 80, color: Colors.white),
                        SizedBox(height: 16),
                        Text(
                          widget.eventName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Include all other existing methods from the original file
  // (keeping them unchanged for brevity)

  Widget _buildGlassmorphicButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.1),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 48,
            height: 48,
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  // Continue with other existing methods...
  // (I'll include the key ones, but you should keep all methods from the original file)

  Widget _buildEventInfoCard() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
              Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
            ],
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.event_rounded,
                    color: Theme.of(context).primaryColor,
                    size: 28,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Event Information',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            _buildInfoRow(Icons.calendar_today, 'Date',
                DateFormat('EEEE, MMMM dd, yyyy').format(widget.eventDate)),
            _buildInfoRow(Icons.access_time, 'Time', widget.eventTime.format(context)),
            _buildInfoRow(Icons.category, 'Category', _getEventCategory(widget.eventName)),
            _buildInfoRow(Icons.confirmation_number, 'Registration ID', _registrationId),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendeeCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
            Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Attendee Information',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildInfoRow(Icons.account_circle, 'Name', widget.attendeeName),
          _buildInfoRow(Icons.email, 'Email', widget.attendeeEmail),
          _buildInfoRow(Icons.verified, 'Status', 'Confirmed'),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(String description) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
            Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.description_rounded,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'About This Event',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            description,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
            Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Location & Venue',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildInfoRow(Icons.business, 'Venue', _getEventVenue(widget.eventName)),
          _buildInfoRow(Icons.map, 'Address', _getEventAddress(widget.eventName)),
          _buildInfoRow(Icons.directions, 'Parking', 'Available on-site'),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.white),
                      SizedBox(width: 12),
                      Text('Event added to calendar!'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: EdgeInsets.all(16),
                ),
              );
              HapticFeedback.mediumImpact();
            },
            icon: Icon(Icons.calendar_today_rounded),
            label: Text('Add to Calendar', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              shadowColor: Theme.of(context).primaryColor.withOpacity(0.4),
            ),
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.download, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Ticket downloaded!'),
                        ],
                      ),
                      backgroundColor: Colors.blue,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: EdgeInsets.all(16),
                    ),
                  );
                  HapticFeedback.selectionClick();
                },
                icon: Icon(Icons.download_rounded),
                label: Text('Download', style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDarkMode ? Colors.white : Theme.of(context).primaryColor,
                  side: BorderSide(
                    color: isDarkMode ? Colors.white.withOpacity(0.3) : Theme.of(context).primaryColor,
                    width: 2,
                  ),
                  padding: EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.directions, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Opening directions...'),
                        ],
                      ),
                      backgroundColor: Colors.orange,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: EdgeInsets.all(16),
                    ),
                  );
                  HapticFeedback.selectionClick();
                },
                icon: Icon(Icons.directions_rounded),
                label: Text('Directions', style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDarkMode ? Colors.white : Theme.of(context).primaryColor,
                  side: BorderSide(
                    color: isDarkMode ? Colors.white.withOpacity(0.3) : Theme.of(context).primaryColor,
                    width: 2,
                  ),
                  padding: EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getEventCategory(String eventName) {
    final categories = {
      'Tech Conference 2025': 'Technology & Innovation',
      'Music Festival Summer': 'Music & Entertainment',
      'Sports Championship': 'Sports & Recreation',
      'Art & Culture Expo': 'Arts & Culture',
      'Food & Wine Festival': 'Food & Beverage'
    };
    return categories[eventName] ?? 'General';
  }

  String _getEventVenue(String eventName) {
    final venues = {
      'Tech Conference 2025': 'Tech Innovation Center',
      'Music Festival Summer': 'Riverside Park Amphitheater',
      'Sports Championship': 'Olympic Sports Complex',
      'Art & Culture Expo': 'Metropolitan Art Gallery',
      'Food & Wine Festival': 'Downtown Convention Center'
    };
    return venues[eventName] ?? 'Event Venue';
  }

  String _getEventAddress(String eventName) {
    final addresses = {
      'Tech Conference 2025': '123 Innovation Drive, Tech City, TC 12345',
      'Music Festival Summer': '456 Riverside Blvd, Music Town, MT 67890',
      'Sports Championship': '789 Olympic Way, Sports City, SC 11111',
      'Art & Culture Expo': '321 Gallery Street, Art District, AD 22222',
      'Food & Wine Festival': '654 Convention Ave, Downtown, DT 33333'
    };
    return addresses[eventName] ?? '123 Event Street, Event City, EC 12345';
  }
}