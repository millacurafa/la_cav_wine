import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/camera_overlay_widget.dart';
import './widgets/scanner_controls_widget.dart';
import './widgets/scanner_header_widget.dart';

class WineScanner extends StatefulWidget {
  const WineScanner({super.key});

  @override
  State<WineScanner> createState() => _WineScannerState();
}

class _WineScannerState extends State<WineScanner>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  bool _isBarcodeMode = false;
  bool _isScanning = false;
  bool _isCapturing = false;
  double _scanConfidence = 0.0;
  String _currentScanningTip = 'Mantén firme el dispositivo';
  XFile? _capturedImage;

  late AnimationController _scanAnimationController;
  late Animation<double> _scanAnimation;

  final ImagePicker _imagePicker = ImagePicker();

  // Mock recent scans for demonstration
  final List<String> _recentScans = [
    'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?w=400',
    'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?w=400',
    'https://images.unsplash.com/photo-1547595628-c61a29f496f0?w=400',
  ];

  final List<String> _scanningTips = [
    'Mantén firme el dispositivo',
    'Asegúrate de tener buena iluminación',
    'Centra la etiqueta en el marco',
    'Acércate más a la etiqueta',
    'Evita reflejos en la botella',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAnimations();
    _initializeCamera();
    _startScanningTipRotation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _scanAnimationController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  void _initializeAnimations() {
    _scanAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scanAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scanAnimationController,
      curve: Curves.easeInOut,
    ));

    _scanAnimationController.repeat();
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      if (!await _requestCameraPermission()) {
        _showPermissionDeniedDialog();
        return;
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _showNoCameraDialog();
        return;
      }

      // Select appropriate camera
      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first)
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first);

      // Initialize camera controller
      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      // Apply camera settings
      await _applyCameraSettings();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      if (mounted) {
        _showCameraErrorDialog();
      }
    }
  }

  Future<void> _applyCameraSettings() async {
    if (_cameraController == null) return;

    try {
      // Set focus mode
      await _cameraController!.setFocusMode(FocusMode.auto);

      // Set flash mode (skip on web as it's not supported)
      if (!kIsWeb) {
        try {
          await _cameraController!.setFlashMode(FlashMode.off);
        } catch (e) {
          debugPrint('Flash not supported: $e');
        }
      }

      // Set exposure mode
      try {
        await _cameraController!.setExposureMode(ExposureMode.auto);
      } catch (e) {
        debugPrint('Exposure mode not supported: $e');
      }
    } catch (e) {
      debugPrint('Error applying camera settings: $e');
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true; // Browser handles permissions

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  void _startScanningTipRotation() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isScanning) {
        setState(() {
          _currentScanningTip = _scanningTips[
              (_scanningTips.indexOf(_currentScanningTip) + 1) %
                  _scanningTips.length];
        });
        _startScanningTipRotation();
      }
    });
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isCapturing) {
      return;
    }

    setState(() {
      _isCapturing = true;
      _isScanning = true;
    });

    try {
      // Simulate ML processing with confidence building
      _simulateMLProcessing();

      final XFile photo = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = photo;
      });

      // Simulate successful scan after processing
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        HapticFeedback.heavyImpact();
        _navigateToWineDetails();
      }
    } catch (e) {
      debugPrint('Error capturing photo: $e');
      if (mounted) {
        _showCaptureErrorDialog();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
          _isScanning = false;
          _scanConfidence = 0.0;
        });
      }
    }
  }

  void _simulateMLProcessing() {
    // Simulate confidence building during ML processing
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && _isScanning) {
        setState(() => _scanConfidence = 0.3);
      }
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted && _isScanning) {
        setState(() => _scanConfidence = 0.6);
      }
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && _isScanning) {
        setState(() => _scanConfidence = 0.9);
      }
    });
  }

  Future<void> _selectFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = image;
          _isScanning = true;
        });

        // Simulate processing gallery image
        _simulateMLProcessing();

        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          HapticFeedback.lightImpact();
          _navigateToWineDetails();
        }
      }
    } catch (e) {
      debugPrint('Error selecting from gallery: $e');
      if (mounted) {
        _showGalleryErrorDialog();
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || kIsWeb) return;

    try {
      setState(() {
        _isFlashOn = !_isFlashOn;
      });

      await _cameraController!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      debugPrint('Error toggling flash: $e');
      setState(() {
        _isFlashOn = false;
      });
    }
  }

  void _toggleScanMode() {
    setState(() {
      _isBarcodeMode = !_isBarcodeMode;
      _currentScanningTip = _isBarcodeMode
          ? 'Centra el código de barras'
          : 'Centra la etiqueta en el marco';
    });
  }

  void _navigateToWineDetails() {
    Navigator.pushNamed(context, '/wine-details');
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permiso de Cámara Requerido'),
        content: const Text(
          'Para escanear etiquetas de vino, necesitamos acceso a tu cámara. '
          'Por favor, habilita el permiso en la configuración de la aplicación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Configuración'),
          ),
        ],
      ),
    );
  }

  void _showNoCameraDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cámara No Disponible'),
        content: const Text(
          'No se pudo acceder a la cámara de tu dispositivo. '
          'Puedes seleccionar una imagen desde tu galería.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _selectFromGallery();
            },
            child: const Text('Abrir Galería'),
          ),
        ],
      ),
    );
  }

  void _showCameraErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error de Cámara'),
        content: const Text(
          'Hubo un problema al inicializar la cámara. '
          'Intenta reiniciar la aplicación o usa la galería.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _selectFromGallery();
            },
            child: const Text('Usar Galería'),
          ),
        ],
      ),
    );
  }

  void _showCaptureErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error al Capturar'),
        content: const Text(
          'No se pudo capturar la imagen. Intenta nuevamente o '
          'verifica que haya suficiente iluminación.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Intentar Nuevamente'),
          ),
        ],
      ),
    );
  }

  void _showGalleryErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error de Galería'),
        content: const Text(
          'No se pudo acceder a la galería. Verifica los permisos '
          'de la aplicación e intenta nuevamente.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          _buildCameraPreview(),

          // Camera overlay
          CameraOverlayWidget(
            isScanning: _isScanning,
            scanningTip: _currentScanningTip,
            confidence: _scanConfidence,
          ),

          // Header controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ScannerHeaderWidget(
              onClose: () => Navigator.of(context).pop(),
              onToggleFlash: _toggleFlash,
              isFlashOn: _isFlashOn,
              showFlash: !kIsWeb, // Hide flash on web
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ScannerControlsWidget(
              onCapture: _capturePhoto,
              onGallery: _selectFromGallery,
              onToggleFlash: _toggleFlash,
              onToggleMode: _toggleScanMode,
              isFlashOn: _isFlashOn,
              isBarcodeMode: _isBarcodeMode,
              isCapturing: _isCapturing,
              recentScans: _recentScans,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized || _cameraController == null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.lightTheme.primaryColor,
              ),
              SizedBox(height: 2.h),
              Text(
                'Inicializando cámara...',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _cameraController!.value.previewSize?.height ?? 0,
          height: _cameraController!.value.previewSize?.width ?? 0,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }
}
