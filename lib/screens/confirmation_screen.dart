import './event_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class ConfirmationPage extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String event;
  final String message;
  final DateTime eventDate;
  final TimeOfDay eventTime;

  ConfirmationPage({
    required this.name,
    required this.email,
    required this.phone,
    required this.event,
    required this.message,
    required this.eventDate,
    required this.eventTime,
  });

  @override
  _ConfirmationPageState createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
  late AnimationController _successAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _successScaleAnimation;
  late Animation<double> _rotationAnimation;

  bool _emailSent = false;
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _successAnimationController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn)
    );

    _slideAnimation = Tween<double>(begin: -30.0, end: 0.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)
    );

    _successScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _successAnimationController, curve: Curves.elasticOut)
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _successAnimationController, curve: Curves.easeInOut)
    );

    _animationController.forward();
    _fabAnimationController.forward();
    _sendConfirmationEmail();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabAnimationController.dispose();
    _successAnimationController.dispose();
    super.dispose();
  }

  void _toggleDarkMode() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
    HapticFeedback.mediumImpact();
  }

  Future<void> _sendConfirmationEmail() async {
    await Future.delayed(Duration(seconds: 2)); // Simulate email sending
    setState(() {
      _emailSent = true;
    });
    _successAnimationController.forward();

    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Confirmation email sent successfully!'),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _viewEventDetails() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, _) =>
            EventDetailsPage(
              eventName: widget.event,
              eventDate: widget.eventDate,
              eventTime: widget.eventTime,
              attendeeName: widget.name,
              attendeeEmail: widget.email,
            ),
        transitionsBuilder: (context, animation, _, child) {
          return SlideTransition(
            position: animation.drive(
                Tween(begin: Offset(1.0, 0.0), end: Offset.zero)
                    .chain(CurveTween(curve: Curves.easeOutCubic))
            ),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        transitionDuration: Duration(milliseconds: 500),
      ),
    );
  }

  Future<void> _shareEvent() async {
    final eventDateTime = DateTime(
      widget.eventDate.year,
      widget.eventDate.month,
      widget.eventDate.day,
      widget.eventTime.hour,
      widget.eventTime.minute,
    );

    final shareText = '''
🎉 I'm attending ${widget.event}!

📅 Date: ${DateFormat('EEEE, MMMM dd, yyyy').format(widget.eventDate)}
⏰ Time: ${widget.eventTime.format(context)}
👤 Registered by: ${widget.name}

Join me at this amazing event! #EventHub #${widget.event.replaceAll(' ', '')}
    ''';

    // In a real app, you would use share_plus package
    // Share.share(shareText);

    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.share, color: Colors.white),
            SizedBox(width: 12),
            Text('Event details copied to clipboard!'),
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
        body: Container(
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
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        _buildEnhancedAppBar(),
                        SizedBox(height: 40),
                        _buildSuccessIcon(),
                        SizedBox(height: 30),
                        _buildSuccessMessage(),
                        if (_emailSent) _buildEmailConfirmation(),
                        SizedBox(height: 40),
                        _buildRegistrationDetailsCard(),
                        SizedBox(height: 30),
                        _buildActionButtons(),
                        SizedBox(height: 100), // Space for FAB
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: ScaleTransition(
          scale: _fabAnimationController,
          child: FloatingActionButton.extended(
            onPressed: _shareEvent,
            backgroundColor: Theme
                .of(context)
                .primaryColor,
            foregroundColor: Colors.white,
            icon: Icon(Icons.share_rounded),
            label: Text(
                'Share Event', style: TextStyle(fontWeight: FontWeight.bold)),
            elevation: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildGlassmorphicButton(
          icon: Icons.arrow_back_rounded,
          onPressed: () => Navigator.pop(context),
        ),
        Text(
          'Registration Complete',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        _buildGlassmorphicButton(
          icon: isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onPressed: _toggleDarkMode,
        ),
      ],
    );
  }

  Widget _buildGlassmorphicButton(
      {required IconData icon, required VoidCallback onPressed}) {
    return Container(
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

  Widget _buildSuccessIcon() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: RotationTransition(
        turns: _rotationAnimation,
        child: Hero(
          tag: 'confirmation-icon',
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.shade400,
                  Colors.green.shade600,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 30,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle_rounded,
              size: 80,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              LinearGradient(
                colors: [Colors.white, Colors.white.withOpacity(0.8)],
              ).createShader(bounds),
          child: Text(
            'Registration Successful! 🎉',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'You\'re all set for an amazing experience!',
          style: TextStyle(
            fontSize: 18,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmailConfirmation() {
    return AnimatedBuilder(
      animation: _successScaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _successScaleAnimation.value,
          child: Container(
            margin: EdgeInsets.only(top: 20),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.withOpacity(0.2),
                  Colors.green.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.email_rounded, color: Colors.green.shade300,
                    size: 20),
                SizedBox(width: 12),
                Text(
                  'Confirmation email sent!',
                  style: TextStyle(
                    color: Colors.green.shade300,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRegistrationDetailsCard() {
    return Container(
      padding: EdgeInsets.all(28),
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
                  color: Theme
                      .of(context)
                      .primaryColor
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  color: Theme
                      .of(context)
                      .primaryColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Registration Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
              IconButton(
                onPressed: _shareEvent,
                icon: Icon(Icons.share_rounded, color: Theme
                    .of(context)
                    .primaryColor),
                tooltip: 'Share Event',
                iconSize: 28,
              ),
            ],
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 20),
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme
                      .of(context)
                      .primaryColor
                      .withOpacity(0.3),
                  Theme
                      .of(context)
                      .primaryColor,
                  Theme
                      .of(context)
                      .primaryColor
                      .withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          _buildDetailRow(Icons.person_rounded, 'Name', widget.name),
          _buildDetailRow(Icons.email_rounded, 'Email', widget.email),
          _buildDetailRow(Icons.phone_rounded, 'Phone', widget.phone),
          _buildDetailRow(Icons.event_rounded, 'Event', widget.event),
          _buildDetailRow(
              Icons.calendar_today_rounded,
              'Date',
              DateFormat('EEEE, MMMM dd, yyyy').format(widget.eventDate)
          ),
          _buildDetailRow(
              Icons.access_time_rounded,
              'Time',
              widget.eventTime.format(context)
          ),
          if (widget.message.isNotEmpty)
            _buildDetailRow(Icons.message_rounded, 'Message', widget.message),
          SizedBox(height: 24),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme
                      .of(context)
                      .primaryColor
                      .withOpacity(0.1),
                  Theme
                      .of(context)
                      .primaryColor
                      .withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme
                  .of(context)
                  .primaryColor
                  .withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_rounded, color: Theme
                    .of(context)
                    .primaryColor, size: 24),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Email Confirmation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.grey
                              .shade800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Event confirmation has been sent to ${widget.email}',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.grey.shade300 : Colors.grey
                              .shade600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
            onPressed: _viewEventDetails,
            icon: Icon(Icons.visibility_rounded),
            label: Text('View Event Details',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme
                  .of(context)
                  .primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 8,
              shadowColor: Theme
                  .of(context)
                  .primaryColor
                  .withOpacity(0.4),
            ),
          ),
        ),
        SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.add_rounded),
            label: Text('Register for Another Event',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            style: OutlinedButton.styleFrom(
              foregroundColor: isDarkMode ? Colors.white : Theme
                  .of(context)
                  .primaryColor,
              backgroundColor: isDarkMode
                  ? Colors.white.withOpacity(0.1)
                  : Colors.white.withOpacity(0.9),
              side: BorderSide(
                color: isDarkMode ? Colors.white.withOpacity(0.3) : Theme
                    .of(context)
                    .primaryColor,
                width: 2,
              ),
              padding: EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () =>
                _launchURL('https://www.eventbrite.com/d/online/events/'),
            icon: Icon(Icons.explore_rounded),
            label: Text('Browse More Events',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.transparent,
              side: BorderSide(color: Colors.white.withOpacity(0.6), width: 2),
              padding: EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Theme
                  .of(context)
                  .primaryColor
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Theme
                  .of(context)
                  .primaryColor,
              size: 22,
            ),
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
                    color: isDarkMode ? Colors.grey.shade400 : Colors.grey
                        .shade600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}