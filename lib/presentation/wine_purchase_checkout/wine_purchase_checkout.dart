import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/address_selection_modal.dart';
import './widgets/checkout_progress_indicator.dart';
import './widgets/delivery_address_section.dart';
import './widgets/delivery_options_section.dart';
import './widgets/order_notes_section.dart';
import './widgets/order_summary_card.dart';
import './widgets/payment_method_section.dart';

class WinePurchaseCheckout extends StatefulWidget {
  const WinePurchaseCheckout({super.key});

  @override
  State<WinePurchaseCheckout> createState() => _WinePurchaseCheckoutState();
}

class _WinePurchaseCheckoutState extends State<WinePurchaseCheckout> {
  int currentStep = 0;
  String selectedDeliveryOption = "standard";
  String selectedPaymentMethod = "credit_card_1";
  Map<String, dynamic> selectedAddress = {};
  final TextEditingController notesController = TextEditingController();
  bool isProcessingOrder = false;

  final List<String> checkoutSteps = [
    'Resumen',
    'Entrega',
    'Pago',
    'Confirmar'
  ];

  final Map<String, dynamic> orderData = {
    "wines": [
      {
        "id": "1",
        "name": "Cabernet Sauvignon Reserva",
        "winery": "Viña Santa Rita",
        "image":
            "https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?fm=jpg&q=60&w=3000",
        "quantity": 2,
        "price": "\$ 24.990",
        "unitPrice": 12495,
      },
      {
        "id": "2",
        "name": "Chardonnay Gran Reserva",
        "winery": "Concha y Toro",
        "image":
            "https://images.unsplash.com/photo-1551538827-9c037cb4f32a?fm=jpg&q=60&w=3000",
        "quantity": 1,
        "price": "\$ 18.990",
        "unitPrice": 18990,
      }
    ],
    "subtotal": "\$ 43.980",
    "shipping": "\$ 3.990",
    "tax": "\$ 8.354",
    "total": "\$ 56.324",
  };

  final List<Map<String, dynamic>> savedAddresses = [
    {
      "id": "1",
      "name": "Casa",
      "street": "Av. Providencia 1234, Depto 501",
      "comuna": "Providencia",
      "region": "Región Metropolitana",
      "postalCode": "7500000",
      "phone": "+56 9 8765 4321",
      "isDefault": true,
    },
    {
      "id": "2",
      "name": "Oficina",
      "street": "Av. Apoquindo 4501, Piso 12",
      "comuna": "Las Condes",
      "region": "Región Metropolitana",
      "postalCode": "7550000",
      "phone": "+56 2 2345 6789",
      "isDefault": false,
    },
  ];

  final List<Map<String, dynamic>> deliveryOptions = [
    {
      "id": "standard",
      "name": "Envío Estándar",
      "description": "Entrega en días hábiles",
      "price": "\$ 3.990",
      "estimatedDelivery": "3-5 días hábiles",
      "isAvailable": true,
    },
    {
      "id": "express",
      "name": "Envío Express",
      "description": "Entrega rápida",
      "price": "\$ 7.990",
      "estimatedDelivery": "1-2 días hábiles",
      "isAvailable": true,
    },
    {
      "id": "same_day",
      "name": "Entrega el Mismo Día",
      "description": "Solo en Santiago centro",
      "price": "\$ 12.990",
      "estimatedDelivery": "Hoy antes de las 20:00",
      "isAvailable": false,
    },
  ];

  final List<Map<String, dynamic>> paymentMethods = [
    {
      "id": "credit_card_1",
      "type": "credit_card",
      "name": "Tarjeta de Crédito Visa",
      "description": "Visa terminada en 4242",
      "lastFour": "4242",
      "isDefault": true,
    },
    {
      "id": "webpay",
      "type": "webpay",
      "name": "WebPay Plus",
      "description": "Pago seguro con Transbank",
      "lastFour": null,
      "isDefault": false,
    },
    {
      "id": "bank_transfer",
      "type": "bank_transfer",
      "name": "Transferencia Bancaria",
      "description": "Pago por transferencia",
      "lastFour": null,
      "isDefault": false,
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedAddress =
        savedAddresses.firstWhere((addr) => addr["isDefault"] == true);
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Finalizar Compra',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back_ios',
            color: theme.colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            CheckoutProgressIndicator(
              currentStep: currentStep,
              steps: checkoutSteps,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    OrderSummaryCard(orderData: orderData),
                    DeliveryAddressSection(
                      selectedAddress: selectedAddress,
                      onChangeAddress: _showAddressSelectionModal,
                    ),
                    DeliveryOptionsSection(
                      deliveryOptions: deliveryOptions,
                      selectedOptionId: selectedDeliveryOption,
                      onOptionSelected: (optionId) {
                        setState(() {
                          selectedDeliveryOption = optionId;
                        });
                      },
                    ),
                    PaymentMethodSection(
                      paymentMethods: paymentMethods,
                      selectedMethodId: selectedPaymentMethod,
                      onMethodSelected: (methodId) {
                        setState(() {
                          selectedPaymentMethod = methodId;
                        });
                      },
                      onAddCard: _showAddCardDialog,
                    ),
                    OrderNotesSection(
                      notesController: notesController,
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomSheet(context),
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isFormValid = _isFormValid();

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total a Pagar:',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  orderData["total"] as String,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    isFormValid && !isProcessingOrder ? _processOrder : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFormValid
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: isFormValid ? 2 : 0,
                ),
                child: isProcessingOrder
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'Procesando Pago...',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'lock',
                            color: theme.colorScheme.onPrimary,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Realizar Pedido',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isFormValid() {
    return selectedAddress.isNotEmpty &&
        selectedDeliveryOption.isNotEmpty &&
        selectedPaymentMethod.isNotEmpty;
  }

  void _showAddressSelectionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddressSelectionModal(
        addresses: savedAddresses,
        selectedAddressId: selectedAddress["id"] as String,
        onAddressSelected: (address) {
          setState(() {
            selectedAddress = address;
          });
        },
        onAddNewAddress: _showAddAddressDialog,
      ),
    );
  }

  void _showAddAddressDialog() {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Dirección'),
        content: const Text(
            'Funcionalidad de agregar nueva dirección próximamente disponible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showAddCardDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Tarjeta'),
        content: const Text(
            'Funcionalidad de agregar nueva tarjeta próximamente disponible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _processOrder() async {
    setState(() {
      isProcessingOrder = true;
    });

    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 3));

      if (mounted) {
        _showOrderSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        _showOrderErrorDialog();
      }
    } finally {
      if (mounted) {
        setState(() {
          isProcessingOrder = false;
        });
      }
    }
  }

  void _showOrderSuccessDialog() {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'check_circle',
                color: theme.colorScheme.primary,
                size: 48,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              '¡Pedido Confirmado!',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'Tu pedido #WC-2025-001 ha sido procesado exitosamente.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              'Recibirás un email de confirmación con los detalles del seguimiento.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/wine-discovery-home',
                    (route) => false,
                  );
                },
                child: const Text('Continuar Comprando'),
              ),
            ),
            SizedBox(height: 1.h),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/user-profile');
              },
              child: const Text('Ver Mis Pedidos'),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderErrorDialog() {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'error',
                color: theme.colorScheme.error,
                size: 48,
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Error en el Pago',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'No pudimos procesar tu pago. Por favor, verifica tu método de pago e intenta nuevamente.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Revisar Pago'),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _processOrder();
                    },
                    child: const Text('Reintentar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
