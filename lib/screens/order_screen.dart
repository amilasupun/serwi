// Order Management & Sensors - Medagama Gunarathna (10967150)
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../app_theme.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _orderService = OrderService();
  int _prevPendingCount = 0;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String? _listeningOrderId;

  Future<void> _startListening(String orderId) async {
    final available = await _speech.initialize(
      onError: (_) => setState(() => _isListening = false),
    );
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone not available.')),
        );
      }
      return;
    }

    setState(() {
      _isListening = true;
      _listeningOrderId = orderId;
    });

    _speech.listen(
      onResult: (result) {
        final words = result.recognizedWords.toLowerCase();
        if (words.contains('confirm')) {
          _orderService.confirmOrder(orderId);
          _stopListening();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Voice: Order Confirmed!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else if (words.contains('reject')) {
          _orderService.rejectOrder(orderId);
          _stopListening();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Voice: Order Rejected!'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      listenFor: const Duration(seconds: 5),
      pauseFor: const Duration(seconds: 3),
      listenOptions: stt.SpeechListenOptions(cancelOnError: true),
    );
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
      _listeningOrderId = null;
    });
  }

  Future<void> _checkAndVibrate(List<Order> orders) async {
    final pendingCount = orders.where((o) => o.status == 'pending').length;
    if (pendingCount > _prevPendingCount) {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) Vibration.vibrate(duration: 600);
    }
    _prevPendingCount = pendingCount;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Order>>(
      stream: _orderService.getOrdersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kBlack));
        }

        final orders = snapshot.data ?? [];
        _checkAndVibrate(orders);

        final pending = orders.where((o) => o.status == 'pending').toList();
        final others = orders.where((o) => o.status != 'pending').toList();
        final all = [...pending, ...others];

        final today = DateTime.now();
        final todayOrders = orders
            .where(
              (o) =>
                  o.timestamp.year == today.year &&
                  o.timestamp.month == today.month &&
                  o.timestamp.day == today.day,
            )
            .toList();

        return Column(
          children: [
            // Stats bar
            Container(
              color: kBlack,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              child: Row(
                children: [
                  _StatChip(label: 'Today', value: '${todayOrders.length}'),
                  const SizedBox(width: 10),
                  _StatChip(
                    label: 'Pending',
                    value: '${pending.length}',
                    highlight: true,
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    label: 'Confirmed',
                    value:
                        '${orders.where((o) => o.status == "confirmed").length}',
                  ),
                ],
              ),
            ),

            // Listening banner
            if (_isListening)
              Container(
                width: double.infinity,
                color: Colors.green.shade50,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mic, color: Colors.green),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Listening... say "Confirm" or "Reject"',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _stopListening,
                      child: const Text(
                        'Stop',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),

            // Orders list
            Expanded(
              child: all.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 56,
                            color: kGrey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No orders yet',
                            style: TextStyle(color: kGrey, fontSize: 15),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: all.length,
                      itemBuilder: (context, i) {
                        final order = all[i];
                        return _OrderCard(
                          order: order,
                          isListening:
                              _isListening && _listeningOrderId == order.id,
                          onConfirm: () => _orderService.confirmOrder(order.id),
                          onReject: () => _orderService.rejectOrder(order.id),
                          onVoice: () => _startListening(order.id),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// Stat Chip
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatChip({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: highlight ? kWhite : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: highlight ? kBlack : kWhite,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: kGrey,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//  Order Card
class _OrderCard extends StatelessWidget {
  final Order order;
  final bool isListening;
  final VoidCallback onConfirm;
  final VoidCallback onReject;
  final VoidCallback onVoice;

  const _OrderCard({
    required this.order,
    required this.isListening,
    required this.onConfirm,
    required this.onReject,
    required this.onVoice,
  });

  Color get _statusColor {
    switch (order.status) {
      case 'confirmed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String get _statusLabel {
    switch (order.status) {
      case 'confirmed':
        return 'CONFIRMED';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'PENDING';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: order.status == 'pending' ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: order.status == 'pending'
              ? Colors.orange
              : const Color(0xFFEEEEEE),
          width: order.status == 'pending' ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Table ${order.tableNumber}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel,
                    style: TextStyle(
                      color: _statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item.name}  x${item.quantity}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    Text(
                      'Rs. ${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 13, color: kGrey),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Rs. ${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: kBlack,
                  ),
                ),
              ],
            ),
            if (order.status == 'pending') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text('Confirm'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: isListening ? Colors.green : kBlack,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: Icon(
                        isListening ? Icons.mic : Icons.mic_none,
                        color: kWhite,
                        size: 20,
                      ),
                      tooltip: 'Say "Confirm" or "Reject"',
                      onPressed: onVoice,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
