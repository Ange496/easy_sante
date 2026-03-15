import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // --- Constantes ---
  static const Color _primaryColor = Color(0xFF006699);
  static const Color _accentColor = Color(0xFF66CC33);
  static const Color _backgroundColor = Color(0xFFF8FAFD);

  // --- Durées ---
  static const Duration _logoAnimationDuration = Duration(milliseconds: 1800);
  static const Duration _slideDuration = Duration(seconds: 4);
  static const Duration _slideTransitionDuration = Duration(milliseconds: 800);
  static const Duration _autoSlideDelay = Duration(seconds: 2);
  static const Duration _uiTransitionDuration = Duration(milliseconds: 500);

  // --- Controllers & Animations ---
  late final AnimationController _logoController;
  late final Animation<double> _logoFadeAnimation;
  late final Animation<double> _logoScaleAnimation;
  late final Animation<Offset> _logoSlideAnimation;
  late final Animation<double> _titleFadeAnimation;

  late final PageController _pageController;

  int _currentPage = 0;
  bool _showSlides = false;
  bool _isLoading = true;
  bool _showStartButton = false;

  // --- Slides Data ---
  final List<SlideData> _slides = [
    SlideData(
      title: 'Bienvenue sur EasySanté',
      description: 'Votre application de santé complète et intuitive.\nTout ce dont vous avez besoin pour votre santé.',
      imagePath: 'assets/images/bien.jpg',
      color: const Color(0xFF006699),
    ),
    SlideData(
      title: 'Gérez vos rendez-vous',
      description: 'Prenez, modifiez et suivez vos rendez-vous médicaux.\nNotifications et rappels inclus.',
      imagePath: 'assets/images/rdv.jpg',
      color: const Color(0xFF3399CC),
    ),
    SlideData(
      title: 'Vos données en sécurité',
      description: 'Vos informations médicales sont protégées.\nChiffrement et confidentialité garantis.',
      imagePath: 'assets/images/secu.jpg',
      color: const Color(0xFF66CC33),
    ),
  ];

  // --- Timer pour le slideshow ---
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: _logoAnimationDuration,
    );

    _pageController = PageController(viewportFraction: 0.95);

    _initAnimations();
    _startSplashSequence();
  }

  // --- Initialisation Animations ---
  void _initAnimations() {
    // Animation de fondu pour le logo
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeInOut),
      ),
    );

    // Animation d'échelle pour le logo
    _logoScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.5, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 50.0,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50.0,
      ),
    ]).animate(_logoController);

    // Animation de slide pour le logo
    _logoSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    // Animation de fondu pour le titre
    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeInOut),
      ),
    );
  }

  // --- Séquence Splash ---
  void _startSplashSequence() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Simuler un temps de chargement initial
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      // Démarrer l'animation du logo
      await _logoController.forward();

      // Attendre un moment puis afficher les slides
      if (!mounted) return;
      
      setState(() {
        _isLoading = false;
      });

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;
      setState(() {
        _showSlides = true;
      });

      _startAutoSlide();
    });
  }

  void _startAutoSlide() {
    // Nettoyer le timer existant
    _autoSlideTimer?.cancel();
    
    // Démarrer un nouveau timer
    _autoSlideTimer = Timer.periodic(_slideDuration, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_currentPage < _slides.length - 1) {
        _pageController.nextPage(
          duration: _slideTransitionDuration,
          curve: Curves.easeInOut,
        );
      } else {
        // Dernière slide : arrêter le timer et montrer le bouton
        timer.cancel();
        if (mounted) {
          setState(() {
            _showStartButton = true;
          });
        }
      }
    });
  }

  void _onPageChanged(int index) {
    if (!mounted) return;
    
    setState(() {
      _currentPage = index;
      // Réinitialiser le timer si l'utilisateur swipe manuellement
      if (_autoSlideTimer != null && !_autoSlideTimer!.isActive) {
        _startAutoSlide();
      }
      
      // Montrer le bouton seulement sur la dernière slide
      _showStartButton = index == _slides.length - 1;
    });
  }

  void _navigateToLogin() {
    if (!mounted) return;

    // Arrêter le timer
    _autoSlideTimer?.cancel();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const LoginScreen(),
        ),
      ),
    );
  }

  void _skipToLogin() {
    if (!mounted) return;

    // Arrêter le timer
    _autoSlideTimer?.cancel();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const LoginScreen(),
        ),
      ),
    );
  }

  // --- Widget Logo ---
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) {
        return SlideTransition(
          position: _logoSlideAnimation,
          child: Transform.scale(
            scale: _logoScaleAnimation.value,
            child: Opacity(
              opacity: _logoFadeAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: _primaryColor.withOpacity(0.2),
              blurRadius: 40,
              offset: const Offset(0, 20),
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _primaryColor.withOpacity(0.1),
                      _primaryColor.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Icon(
                    Icons.medical_services_outlined,
                    size: 80,
                    color: _primaryColor.withOpacity(0.8),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // --- Widget Titre ---
  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) {
        return Opacity(
          opacity: _titleFadeAnimation.value,
          child: child,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'EasySanté',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: _primaryColor,
              letterSpacing: 1.5,
              height: 1.1,
              shadows: [
                Shadow(
                  color: _primaryColor.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Votre santé, tout simplement.',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade700,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // --- Widget Slide ---
  Widget _buildSlide(SlideData slide, int index) {
    final isActive = index == _currentPage;
    
    return GestureDetector(
      onTap: () {
        if (isActive && index == _slides.length - 1) {
          _navigateToLogin();
        }
      },
      child: AnimatedContainer(
        duration: _uiTransitionDuration,
        margin: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: isActive ? 20 : 40,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: slide.color.withOpacity(isActive ? 0.25 : 0.1),
              blurRadius: isActive ? 30 : 15,
              offset: Offset(0, isActive ? 20 : 10),
              spreadRadius: isActive ? 2 : 0,
            ),
          ],
          border: isActive
              ? Border.all(color: slide.color.withOpacity(0.3), width: 2)
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image de fond
              _buildSlideImage(slide.imagePath, slide.color),
              
              // Overlay gradient amélioré
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 0.7, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.5),
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                ),
              ),
              
              // Contenu textuel
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slide.title,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                        height: 1.2,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 4,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      slide.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.95),
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 2,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Indicateur de page
              Positioned(
                top: 16,
                right: 16,
                child: AnimatedContainer(
                  duration: _uiTransitionDuration,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${index + 1}/${_slides.length}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: slide.color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlideImage(String imagePath, Color color) {
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_search_outlined,
                  size: 60,
                  color: color.withOpacity(0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'Image illustrative',
                  style: TextStyle(
                    color: color.withOpacity(0.7),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Widget Indicateurs de page ---
  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _slides.length,
        (index) => GestureDetector(
          onTap: () {
            _pageController.animateToPage(
              index,
              duration: _slideTransitionDuration,
              curve: Curves.easeInOut,
            );
          },
          child: AnimatedContainer(
            duration: _uiTransitionDuration,
            width: index == _currentPage ? 32 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: index == _currentPage
                  ? _slides[index].color
                  : Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
              boxShadow: index == _currentPage
                  ? [
                      BoxShadow(
                        color: _slides[index].color.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  // --- Widget Bouton Commencer ---
  Widget _buildStartButton() {
    return AnimatedOpacity(
      duration: _uiTransitionDuration,
      opacity: _showStartButton ? 1.0 : 0.0,
      onEnd: () {
        // Permet de maintenir l'espace pour le bouton
        if (!_showStartButton && mounted) {
          setState(() {});
        }
      },
      child: AnimatedSlide(
        duration: _uiTransitionDuration,
        offset: _showStartButton ? Offset.zero : const Offset(0, 0.5),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 20, 32, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: _navigateToLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  elevation: 8,
                  shadowColor: _accentColor.withOpacity(0.4),
                  animationDuration: _uiTransitionDuration,
                ),
                child: AnimatedSwitcher(
                  duration: _uiTransitionDuration,
                  child: Row(
                    key: ValueKey(_showStartButton),
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Commencer',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 24,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _skipToLogin,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey.shade600,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'Passer l\'introduction',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    decorationThickness: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widget Header ---
  Widget _buildHeader() {
    return AnimatedOpacity(
      duration: _uiTransitionDuration,
      opacity: _showSlides ? 1.0 : 0.0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _backgroundColor.withOpacity(0.95),
              _backgroundColor.withOpacity(0.8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo et titre
              Row(
                children: [
                  AnimatedContainer(
                    duration: _uiTransitionDuration,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/logo.png'),
                        fit: BoxFit.contain,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryColor.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'EasySanté',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              
              // Bouton Skip
              TextButton(
                onPressed: _skipToLogin,
                style: TextButton.styleFrom(
                  foregroundColor: _primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Passer',
                      style: TextStyle(
                        color: _primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: _primaryColor.withOpacity(0.8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedContainer(
        duration: _uiTransitionDuration,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.3, 1.0],
            colors: [
              _slides[_currentPage].color.withOpacity(0.1),
              _slides[_currentPage].color.withOpacity(0.05),
              _backgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header avec skip
              if (_showSlides) _buildHeader(),

              // Contenu principal
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 800),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  child: _showSlides
                      ? Column(
                          key: const ValueKey('slides'),
                          children: [
                            // Indicateurs de page
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                              child: _buildPageIndicators(),
                            ),

                            // Slides
                            Expanded(
                              child: PageView.builder(
                                controller: _pageController,
                                onPageChanged: _onPageChanged,
                                itemCount: _slides.length,
                                itemBuilder: (context, index) =>
                                    _buildSlide(_slides[index], index),
                              ),
                            ),

                            // Bouton Commencer
                            _buildStartButton(),
                          ],
                        )
                      : Center(
                          key: const ValueKey('splash'),
                          child: SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _buildLogo(),
                                const SizedBox(height: 40),
                                _buildTitle(),
                                const SizedBox(height: 40),
                                AnimatedOpacity(
                                  duration: _uiTransitionDuration,
                                  opacity: _isLoading ? 1.0 : 0.0,
                                  child: SizedBox(
                                    width: 200,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        backgroundColor:
                                            _primaryColor.withOpacity(0.1),
                                        color: _primaryColor,
                                        minHeight: 8,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          _primaryColor.withOpacity(0.8),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _logoController.dispose();
    _pageController.dispose();
    super.dispose();
  }
}

// --- Modèle Slide ---
class SlideData {
  final String title;
  final String description;
  final String imagePath;
  final Color color;

  const SlideData({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.color,
  });
}