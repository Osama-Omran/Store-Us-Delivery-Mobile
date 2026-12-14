import 'package:storeus_delivery/features/trip/current_trip/data/models/trip_orders_response.dart';

enum TripOrderStatus {
  delivered,
  rescheduled,
  partiallyDelivered,
  pending,
  cancelled,
  unknown,
}

class TripOrderModel {
  const TripOrderModel({
    required this.id,
    required this.stopNumber,
    required this.customerName,
    required this.address,
    required this.phoneNumber,
    required this.orderAmount,
    required this.status,
    this.apiId,
    this.appOrderId,
    this.latitude,
    this.longitude,
    this.paymentStatus,
    this.rawDeliveryStatus,
    num? collectedAmount,
    this.deliveredAmount,
    this.currency = 'EGP',
  }) : reportedCollectedAmount = collectedAmount;

  // Sales Order number displayed on the card.
  final String id;

  // Numeric Trip Order ID from the API.
  final int? apiId;

  // External Store Us app order reference; never used for API navigation.
  final String? appOrderId;

  final int stopNumber;
  final String customerName;
  final String address;
  final String phoneNumber;
  final num? orderAmount;

  final TripOrderStatus status;
  final String? rawDeliveryStatus;
  final String? paymentStatus;

  final double? latitude;
  final double? longitude;

  // Null means the server did not report a collection amount.
  final num? reportedCollectedAmount;
  final num? deliveredAmount;
  final String currency;

  // Preserve the existing non-nullable getter for legacy callers.
  num get collectedAmount => reportedCollectedAmount ?? 0;

  bool get hasCollectedAmount => collectedAmount > 0;

  bool get isPending => status == TripOrderStatus.pending;

  /// Only orders with a completed delivery action can be printed.
  bool get isHandled => _isHandledStatus(status);

  /// Reuse the same print eligibility rule for the order-details API.
  static bool isHandledDeliveryStatus(String? deliveryStatus) {
    final normalized = (deliveryStatus ?? '').trim().toUpperCase();
    return _isHandledStatus(_mapDeliveryStatus(normalized));
  }

  static bool _isHandledStatus(TripOrderStatus status) => switch (status) {
    TripOrderStatus.delivered ||
    TripOrderStatus.partiallyDelivered ||
    TripOrderStatus.rescheduled ||
    TripOrderStatus.cancelled => true,
    _ => false,
  };

  bool get hasPhone => phoneNumber.trim().isNotEmpty;

  bool get hasCoordinates =>
      latitude != null &&
      longitude != null &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;

  bool get isPaymentCollected {
    final payment = paymentStatus?.toUpperCase();

    return payment == 'PAID' || payment == 'COLLECTED';
  }

  factory TripOrderModel.fromApi(TripOrderData data) {
    final rawStatus = data.deliveryStatus.trim().toUpperCase();

    return TripOrderModel(
      id: data.salesOrder,
      apiId: data.id,
      appOrderId: data.appOrderId,
      stopNumber: data.stopOrder,
      customerName: data.customer?.name?.trim().isNotEmpty == true
          ? data.customer!.name!
          : '—',
      address: data.address?.trim() ?? '',
      phoneNumber: data.customer?.phone?.trim() ?? '',
      orderAmount: data.orderTotal,
      collectedAmount: data.collectedAmount,
      deliveredAmount: data.deliveredAmount,
      currency: data.currency?.trim().isNotEmpty == true
          ? data.currency!.trim().toUpperCase()
          : 'EGP',
      status: _mapDeliveryStatus(rawStatus),
      rawDeliveryStatus: rawStatus,
      paymentStatus: data.paymentStatus,
      latitude: data.latitude,
      longitude: data.longitude,
    );
  }

  static TripOrderStatus _mapDeliveryStatus(String status) {
    return switch (status) {
      'PENDING' => TripOrderStatus.pending,

      'DELIVERED' ||
      'COMPLETED' ||
      'FULLY_DELIVERED' ||
      'DELIVERED_FULLY' => TripOrderStatus.delivered,

      'PARTIAL' ||
      'PARTIALLY_DELIVERED' ||
      'PARTIAL_DELIVERED' ||
      'DELIVERED_PARTIALLY' => TripOrderStatus.partiallyDelivered,

      'RESCHEDULED' => TripOrderStatus.rescheduled,

      'CANCELLED' || 'CANCELED' => TripOrderStatus.cancelled,

      _ => TripOrderStatus.unknown,
    };
  }
}
