import 'dart:io';

class PlatformChecker {
  static bool _initialized = false;
  static bool _isDesktop = false;
  
  static Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      // Tentative de vérification sécurisée
      _isDesktop = _checkDesktopSafely();
      _initialized = true;
      print('✅ Plateforme détectée: ${_isDesktop ? 'Desktop' : 'Mobile/Web'}');
    } catch (e) {
      print('⚠️ Impossible de détecter la plateforme: $e');
      _isDesktop = false;
      _initialized = true;
    }
  }
  
  static bool _checkDesktopSafely() {
    try {
      // Vérifications avec try-catch pour chaque appel
      bool isWindows = false;
      bool isLinux = false;
      bool isMacOS = false;
      
      try {
        isWindows = Platform.isWindows;
      } catch (_) {}
      
      try {
        isLinux = Platform.isLinux;
      } catch (_) {}
      
      try {
        isMacOS = Platform.isMacOS;
      } catch (_) {}
      
      return isWindows || isLinux || isMacOS;
    } catch (e) {
      return false;
    }
  }
  
  static bool get isDesktop {
    if (!_initialized) {
      print('⚠️ PlatformChecker non initialisé');
      return false;
    }
    return _isDesktop;
  }
}