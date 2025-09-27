import 'package:flutter/material.dart';
import 'confirmation_screen.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class EventRegistrationHome extends StatefulWidget {
  @override
  _EventRegistrationHomeState createState() => _EventRegistrationHomeState();
}

class _EventRegistrationHomeState extends State<EventRegistrationHome>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
  late AnimationController _headerAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;

  bool isDarkMode = false;
  int currentPage = 0;
  int _currentImageIndex = 0;
  double _formProgress = 0.0;

  // Form data
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();

  String selectedEvent = '';
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final List<String> events = [
    'Tech Conference 2025',
    'Music Festival Summer',
    'Sports Championship',
    'Art & Culture Expo',
    'Food & Wine Festival'
  ];

  final List<String> eventImages = [
    'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
    'https://images.unsplash.com/photo-1493676304819-0d7a8d026dcf?w=800',
    'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=800',
    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=800',
    'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800'
  ];

  final List<String> eventDescriptions = [
    'Join industry leaders in the latest tech innovations and networking opportunities.',
    'Experience amazing live performances from top artists in a vibrant festival atmosphere.',
    'Witness thrilling competitions and celebrate athletic excellence with fellow sports fans.',
    'Discover diverse artistic expressions and cultural heritage from around the world.',
    'Savor exquisite cuisine and fine wines from renowned chefs and vineyards.'
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _headerAnimationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut)
    );

    _slideAnimation = Tween<double>(begin: -50.0, end: 0.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut)
    );

    _animationController.forward();
    _headerAnimationController.forward();
    _startImageTimer();
    _updateFormProgress();
  }

  void _startImageTimer() {
    Future.delayed(Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _currentImageIndex = (_currentImageIndex + 1) % eventImages.length;
        });
        _startImageTimer();
      }
    });
  }

  void _updateFormProgress() {
    int filledFields = 0;
    if (_nameController.text.isNotEmpty) filledFields++;
    if (_emailController.text.isNotEmpty) filledFields++;
    if (_phoneController.text.isNotEmpty) filledFields++;
    if (selectedEvent.isNotEmpty) filledFields++;
    if (selectedDate != null) filledFields++;
    if (selectedTime != null) filledFields++;

    setState(() {
      _formProgress = filledFields / 6;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _fabAnimationController.dispose();
    _headerAnimationController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _toggleDarkMode() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
    HapticFeedback.mediumImpact();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _messageController.clear();
    setState(() {
      selectedEvent = '';
      selectedDate = null;
      selectedTime = null;
    });
    _updateFormProgress();
    HapticFeedback.heavyImpact();

    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.refresh, color: Colors.white),
              SizedBox(width: 12),
              Text('Form reset successfully!'),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          margin: EdgeInsets.all(16),
        )
    );
  }

  bool _validateForm() {
    return _formKey.currentState!.validate() &&
        selectedEvent.isNotEmpty &&
        selectedDate != null &&
        selectedTime != null;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: Colors.purple,
              brightness: isDarkMode ? Brightness.dark : Brightness.light,
            ).copyWith(
              surface: isDarkMode ? Colors.grey.shade800 : Colors.white,
              onSurface: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      _updateFormProgress();
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: Colors.purple,
              brightness: isDarkMode ? Brightness.dark : Brightness.light,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
      _updateFormProgress();
      HapticFeedback.selectionClick();
    }
  }

  void _submitForm() {
    if (_validateForm()) {
      HapticFeedback.heavyImpact();
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, _) =>
              ConfirmationPage(
                name: _nameController.text,
                email: _emailController.text,
                phone: _phoneController.text,
                event: selectedEvent,
                message: _messageController.text,
                eventDate: selectedDate!,
                eventTime: selectedTime!,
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
    } else {
      _showValidationErrors();
    }
  }

  void _showValidationErrors() {
    List<String> errors = [];
    if (_nameController.text.isEmpty) errors.add('Name is required');
    if (_emailController.text.isEmpty) errors.add('Email is required');
    if (_phoneController.text.isEmpty) errors.add('Phone is required');
    if (selectedEvent.isEmpty) errors.add('Select an event');
    if (selectedDate == null) errors.add('Select event date');
    if (selectedTime == null) errors.add('Select event time');

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey.shade800 : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red.shade400,
                ),
                SizedBox(height: 16),
                Text(
                  'Please complete the following:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 16),
                ...errors.map((error) =>
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 8,
                              color: Colors.red.shade400),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              error,
                              style: TextStyle(
                                color: isDarkMode
                                    ? Colors.grey.shade300
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
              ],
            ),
          ),
    );
    HapticFeedback.mediumImpact();
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
              child: Column(
                children: [
                  _buildEnhancedAppBar(),
                  if (currentPage == 1) _buildProgressIndicator(),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() => currentPage = index);
                        if (index == 1) {
                          _fabAnimationController.forward();
                        } else {
                          _fabAnimationController.reverse();
                        }
                      },
                      children: [
                        _buildEnhancedWelcomePage(),
                        _buildEnhancedFormPage(),
                      ],
                    ),
                  ),
                  _buildEnhancedPageIndicator(),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: currentPage == 1 ? ScaleTransition(
          scale: _fabAnimationController,
          child: FloatingActionButton.extended(
            onPressed: _submitForm,
            backgroundColor: Theme
                .of(context)
                .primaryColor,
            foregroundColor: Colors.white,
            icon: Icon(Icons.send_rounded),
            label: Text(
                'Submit', style: TextStyle(fontWeight: FontWeight.bold)),
            elevation: 8,
          ),
        ) : null,
      ),
    );
  }

  Widget _buildEnhancedAppBar() {
    return AnimatedBuilder(
      animation: _headerAnimationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Hero(
                  tag: 'app-title',
                  child: ShaderMask(
                    shaderCallback: (bounds) =>
                        LinearGradient(
                          colors: [
                            Theme
                                .of(context)
                                .primaryColor,
                            Theme
                                .of(context)
                                .primaryColor
                                .withOpacity(0.7),
                          ],
                        ).createShader(bounds),
                    child: Text(
                      'EventHub',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _buildGlassmorphicButton(
                      icon: Icons.search_rounded,
                      onPressed: _showSearchDialog,
                    ),
                    SizedBox(width: 12),
                    _buildGlassmorphicButton(
                      icon: isDarkMode ? Icons.light_mode_rounded : Icons
                          .dark_mode_rounded,
                      onPressed: _toggleDarkMode,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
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
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Registration Progress',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(_formProgress * 100).toInt()}%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _formProgress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme
                    .of(context)
                    .primaryColor,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedWelcomePage() {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            _buildEnhancedImageCarousel(),
            SizedBox(height: 30),
            _buildEnhancedWelcomeCard(),
            SizedBox(height: 30),
            _buildEnhancedFeaturesGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedFormPage() {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Text(
                'Event Registration',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Fill in your details to register for an event',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 30),
              _buildEnhancedTextField(
                controller: _nameController,
                label: 'Full Name *',
                icon: Icons.person_rounded,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
                onChanged: (value) => _updateFormProgress(),
              ),
              SizedBox(height: 20),
              _buildEnhancedTextField(
                controller: _emailController,
                label: 'Email Address *',
                icon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(
                      value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
                onChanged: (value) => _updateFormProgress(),
              ),
              SizedBox(height: 20),
              _buildEnhancedTextField(
                controller: _phoneController,
                label: 'Contact Number *',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your contact number';
                  }
                  if (!RegExp(r'^\d{10,15}$').hasMatch(value)) {
                    return 'Please enter a valid phone number (10-15 digits)';
                  }
                  return null;
                },
                onChanged: (value) => _updateFormProgress(),
              ),
              SizedBox(height: 20),
              _buildEnhancedEventSelection(),
              SizedBox(height: 20),
              _buildEnhancedDateTimeSelection(),
              SizedBox(height: 20),
              _buildEnhancedTextField(
                controller: _messageController,
                label: 'Message / Notes (Optional)',
                icon: Icons.message_rounded,
                maxLines: 4,
              ),
              SizedBox(height: 80), // Extra space for floating action button
            ],
          ),
        ),
      ),
    );
  }

  // Continue with remaining methods...
  // (The rest of the enhanced UI methods from the original file would go here)
  // For brevity, I'll include just a few key ones:

  Widget _buildEnhancedImageCarousel() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        height: 240,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: eventImages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentImageIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          eventImages[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Theme
                                        .of(context)
                                        .primaryColor,
                                    Theme
                                        .of(context)
                                        .primaryColor
                                        .withOpacity(0.7),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.event, size: 64,
                                        color: Colors.white),
                                    SizedBox(height: 16),
                                    Text(
                                      events[index],
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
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
                              stops: [0.0, 0.5, 1.0],
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.2),
                                Colors.black.withOpacity(0.8),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 24,
                          left: 24,
                          right: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.3)),
                                ),
                                child: Text(
                                  'Featured Event',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                events[index],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                eventDescriptions[index],
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: eventImages
                    .asMap()
                    .entries
                    .map((entry) {
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    width: _currentImageIndex == entry.key ? 24 : 8,
                    height: 8,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentImageIndex == entry.key
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Add remaining methods from the original enhanced file...
  // (Due to length constraints, I'm including the structure. You'll need to add the remaining methods like _buildEnhancedWelcomeCard, _buildEnhancedFeaturesGrid, etc.)

  Widget _buildEnhancedWelcomeCard() {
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
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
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
                  Icons.celebration_rounded,
                  color: Theme
                      .of(context)
                      .primaryColor,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Welcome to EventHub',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            'Discover and register for amazing events happening around you. From tech conferences to music festivals, we connect you with experiences that matter.',
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _pageController.nextPage(
                        duration: Duration(milliseconds: 400),
                        curve: Curves.easeInOutCubic,
                      ),
                  icon: Icon(Icons.rocket_launch_rounded),
                  label: Text('Get Started'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme
                        .of(context)
                        .primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 8,
                    shadowColor: Theme
                        .of(context)
                        .primaryColor
                        .withOpacity(0.4),
                  ),
                ),
              ),
              SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    _launchURL('https://www.eventbrite.com/d/online/events/'),
                icon: Icon(Icons.info_outline_rounded),
                label: Text('Learn More'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme
                      .of(context)
                      .primaryColor,
                  side: BorderSide(color: Theme
                      .of(context)
                      .primaryColor),
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedFeaturesGrid() {
    final features = [
      {
        'icon': Icons.flash_on_rounded,
        'title': 'Instant Registration',
        'desc': 'Register for events in seconds with our streamlined process',
        'color': Colors.orange,
      },
      {
        'icon': Icons.notifications_active_rounded,
        'title': 'Smart Notifications',
        'desc': 'Get timely updates and reminders about your events',
        'color': Colors.blue,
      },
      {
        'icon': Icons.location_on_rounded,
        'title': 'Discover Nearby',
        'desc': 'Find exciting events happening in your area',
        'color': Colors.green,
      },
      {
        'icon': Icons.star_rounded,
        'title': 'Rate & Review',
        'desc': 'Share your experience and help others choose',
        'color': Colors.purple,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why Choose EventHub?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.grey.shade800,
          ),
        ),
        SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final feature = features[index];
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
                    Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: (feature['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        feature['icon'] as IconData,
                        size: 32,
                        color: feature['color'] as Color,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      feature['title'] as String,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.grey.shade800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      feature['desc'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey
                            .shade600,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEnhancedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
            Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        onChanged: onChanged,
        style: TextStyle(
          fontSize: 16,
          color: isDarkMode ? Colors.white : Colors.grey.shade800,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Container(
            margin: EdgeInsets.only(left: 16, right: 12),
            child: Icon(
              icon,
              color: Theme
                  .of(context)
                  .primaryColor,
              size: 24,
            ),
          ),
          labelStyle: TextStyle(
            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          errorStyle: TextStyle(
            color: Colors.red.shade400,
            fontSize: 12,
          ),
          floatingLabelStyle: TextStyle(
            color: Theme
                .of(context)
                .primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedEventSelection() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
            Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event_rounded,
                  color: Theme
                      .of(context)
                      .primaryColor,
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'Select Your Event',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            ...events
                .asMap()
                .entries
                .map((entry) {
              int index = entry.key;
              String event = entry.value;
              bool isSelected = selectedEvent == event;

              return AnimatedContainer(
                duration: Duration(milliseconds: 300),
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: isSelected
                      ? Theme
                      .of(context)
                      .primaryColor
                      .withOpacity(0.1)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? Theme
                        .of(context)
                        .primaryColor
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedEvent = event;
                      });
                      _updateFormProgress();
                      HapticFeedback.selectionClick();
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? Theme
                                    .of(context)
                                    .primaryColor
                                    : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? Container(
                              margin: EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Theme
                                    .of(context)
                                    .primaryColor,
                              ),
                            )
                                : null,
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode ? Colors.white : Colors
                                        .grey.shade800,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  eventDescriptions[index],
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDarkMode
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedDateTimeSelection() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(isDarkMode ? 0.1 : 0.9),
            Colors.white.withOpacity(isDarkMode ? 0.05 : 0.8),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  color: Theme
                      .of(context)
                      .primaryColor,
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'When is your event?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildDateTimeButton(
                    icon: Icons.calendar_today_rounded,
                    label: selectedDate != null
                        ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                        : 'Select Date',
                    onTap: _selectDate,
                    isSelected: selectedDate != null,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildDateTimeButton(
                    icon: Icons.access_time_rounded,
                    label: selectedTime != null
                        ? selectedTime!.format(context)
                        : 'Select Time',
                    onTap: _selectTime,
                    isSelected: selectedTime != null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isSelected
                ? Theme
                .of(context)
                .primaryColor
                .withOpacity(0.1)
                : Colors.transparent,
            border: Border.all(
              color: isSelected
                  ? Theme
                  .of(context)
                  .primaryColor
                  : (isDarkMode ? Colors.white.withOpacity(0.3) : Colors.grey
                  .shade300),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Theme
                    .of(context)
                    .primaryColor
                    : (isDarkMode ? Colors.grey.shade400 : Colors.grey
                    .shade600),
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Theme
                        .of(context)
                        .primaryColor
                        : (isDarkMode ? Colors.grey.shade400 : Colors.grey
                        .shade600),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedPageIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () =>
                _pageController.animateToPage(
                  0,
                  duration: Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                ),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              width: currentPage == 0 ? 32 : 12,
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: currentPage == 0
                    ? LinearGradient(
                  colors: [
                    Theme
                        .of(context)
                        .primaryColor,
                    Theme
                        .of(context)
                        .primaryColor
                        .withOpacity(0.7),
                  ],
                )
                    : null,
                color: currentPage == 0
                    ? null
                    : Colors.white.withOpacity(0.4),
              ),
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: () =>
                _pageController.animateToPage(
                  1,
                  duration: Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                ),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              width: currentPage == 1 ? 32 : 12,
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: currentPage == 1
                    ? LinearGradient(
                  colors: [
                    Theme
                        .of(context)
                        .primaryColor,
                    Theme
                        .of(context)
                        .primaryColor
                        .withOpacity(0.7),
                  ],
                )
                    : null,
                color: currentPage == 1
                    ? null
                    : Colors.white.withOpacity(0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDarkMode ? Color(0xFF2C2C2E) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: Theme
                            .of(context)
                            .primaryColor,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Find Events',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.grey
                              .shade800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  ...events.map((event) =>
                      Container(
                        margin: EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              _pageController.animateToPage(
                                1,
                                duration: Duration(milliseconds: 400),
                                curve: Curves.easeInOutCubic,
                              );
                              setState(() {
                                selectedEvent = event;
                              });
                              _updateFormProgress();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDarkMode
                                      ? Colors.white.withOpacity(0.1)
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.event_rounded,
                                    color: Theme
                                        .of(context)
                                        .primaryColor,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      event,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: isDarkMode
                                            ? Colors.white
                                            : Colors.grey.shade800,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )).toList(),
                ],
              ),
            ),
          ),
    );
  }
}