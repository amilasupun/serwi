// Order Service - Medagama Gunarathna (10967150)
import 'package:cloud_firestore/cloud_firestore.dart'hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order.dart';

class OrderService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _restaurantId => _auth.currentUser!.uid;

  CollectionReference get _ordersRef =>
      _db.collection('restaurants').doc(_restaurantId).collection('orders');

  //  Real time stream
  Stream<List<Order>> getOrdersStream() {
    return _ordersRef
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => Order.fromMap(d.id, d.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<void> confirmOrder(String orderId) async =>
      await _ordersRef.doc(orderId).update({'status': 'confirmed'});

  Future<void> rejectOrder(String orderId) async =>
      await _ordersRef.doc(orderId).update({'status': 'rejected'});
}
