import 'package:material_ui/material_ui.dart';
import 'package:storeus_delivery/core/widgets/app_order_id_label.dart';
import 'package:storeus_delivery/core/printing/order_receipt_loader.dart';
import 'package:storeus_delivery/core/printing/receipt_print_button.dart';
import 'package:storeus_delivery/core/helpers/functions/extensions.dart';
import 'package:storeus_delivery/core/theme/app_colors.dart';
import 'package:storeus_delivery/features/trip/current_trip/data/models/trip_order_model.dart';

import '../utils/trip_amount_formatter.dart';
import '../utils/trip_order_navigation.dart';
import 'trip_order_contact_line.dart';
import 'trip_order_status.dart';
import 'trip_pending_order_actions.dart';

import 'package:storeus_delivery/core/theme/text_styles.dart';

class TripOrderCard extends StatelessWidget {
  const TripOrderCard({
    super.key,
    required this.order,
    required this.tripID,
    this.onCallCustomer,
    this.onOpenDirections,
  });

  final TripOrderModel order;
  final int tripID;
  final VoidCallback? onCallCustomer;
  final VoidCallback? onOpenDirections;

  @override
  Widget build(BuildContext context) {
    final status = TripOrderStatusStyle.forOrder(context, order);
    final paymentTag = _PaymentTagData.forOrder(context, order);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white0,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.grey3),
        boxShadow: [
          BoxShadow(
            color: AppColors.black1.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ======= Stop & Customer ======= //
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 49,
                      height: 49,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: status.numberBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${order.stopNumber}',
                        style: Styles.textStyle21.copyWith(
                          fontWeight: FontWeight.w900,
                          color: status.numberForeground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.customerName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Styles.textStyle17.copyWith(
                              height: 1.3,
                              color: AppColors.black1,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            order.id,
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Styles.textStyle12.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          AppOrderIdLabel(appOrderId: order.appOrderId),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                // Status stays a separately readable chip on narrow screens.
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TripOrderStatusBadge(style: status),
                ),

                if (order.address.trim().isNotEmpty ||
                    hasValidOrderPhone(order.phoneNumber)) ...[
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.grey5.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        if (order.address.trim().isNotEmpty)
                          TripOrderContactLine(
                            icon: Icons.location_on_outlined,
                            text: order.address,
                          ),
                        if (hasValidOrderPhone(order.phoneNumber)) ...[
                          if (order.address.trim().isNotEmpty)
                            const SizedBox(height: 7),
                          TripOrderContactLine(
                            icon: Icons.phone_outlined,
                            text: order.phoneNumber,
                            isPhone: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),
                // ======= Order Amount ======= //
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.strings.order_value,
                            style: Styles.textStyle12.copyWith(
                              color: AppColors.grey4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            order.orderAmount == null
                                ? '—'
                                : formatTripAmount(
                                    context,
                                    order.orderAmount!,
                                    currency: order.currency,
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Styles.textStyle22.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (paymentTag != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: _PaymentTag(
                          title: paymentTag.title,
                          color: paymentTag.color,
                          background: paymentTag.background,
                        ),
                      ),
                    ],
                  ],
                ),
                if (order.hasCollectedAmount) ...[
                  const SizedBox(height: 10),
                  _CollectedAmountRow(order: order),
                ],
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: AppColors.grey3),

          // ======= Original Bottom Actions ======= //
          if (order.isPending)
            TripPendingOrderActions(
              tripID: tripID,
              orderID: order.apiId,
              order: order,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SizedBox(
                height: 45,
                child: TextButton.icon(
                  onPressed: () => openTripOrderDetails(
                    context,
                    tripID: tripID,
                    orderID: order.apiId,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    backgroundColor: AppColors.blue5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined, size: 19),
                  label: Text(
                    context.strings.view_delivery_details,
                    style: Styles.base.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          // Do not show print action before a delivery action is taken.
          if (order.isHandled && order.apiId != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: SizedBox(
                width: double.infinity,
                child: ReceiptPrintButton(
                  receiptBuilder: () => OrderReceiptLoader.load(
                    tripId: tripID,
                    orderId: order.apiId!,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Show the actual server-reported amount, regardless of payment status.
class _CollectedAmountRow extends StatelessWidget {
  const _CollectedAmountRow({required this.order});

  final TripOrderModel order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.green1,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.payments_outlined, color: AppColors.green0, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.strings.collected_so_far,
              style: Styles.textStyle12.copyWith(color: AppColors.green0),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              formatTripAmount(
                context,
                order.collectedAmount,
                currency: order.currency,
              ),
              textAlign: TextAlign.end,
              style: Styles.textStyle17.copyWith(
                color: AppColors.green0,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Visual presentation only: payment collection is independent of delivery.
/// Never infer full collection from delivery_status or operation_completed.
class _PaymentTagData {
  const _PaymentTagData({
    required this.title,
    required this.color,
    required this.background,
  });

  final String title;
  final Color color;
  final Color background;

  static _PaymentTagData? forOrder(BuildContext context, TripOrderModel order) {
    final paymentStatus = order.paymentStatus
        ?.trim()
        .toUpperCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');

    if (paymentStatus == null || paymentStatus.isEmpty) {
      // Unknown is not the same as "not collected".
      return null;
    }

    switch (paymentStatus) {
      case 'PAID':
      case 'COLLECTED':
      case 'FULLY_PAID':
      case 'FULLY_COLLECTED':
        return _PaymentTagData(
          title: context.strings.payment_collected,
          color: AppColors.green0,
          background: AppColors.green1,
        );

      case 'PARTIAL':
      case 'PARTIALLY_PAID':
      case 'PARTIAL_PAID':
      case 'PARTIALLY_COLLECTED':
      case 'PARTIAL_COLLECTED':
      case 'PARTIAL_COLLECTION':
      case 'PARTIAL_PAYMENT':
        return _PaymentTagData(
          title: context.strings.order_collection_incomplete,
          color: AppColors.orange0,
          background: AppColors.orange1,
        );

      case 'PENDING':
      case 'UNPAID':
      case 'NOT_PAID':
      case 'NOT_COLLECTED':
      case 'PAYMENT_PENDING':
      case 'COLLECTION_PENDING':
        // If we know some cash was collected, avoid saying "none".
        if (order.collectedAmount > 0) {
          return _PaymentTagData(
            title: context.strings.order_collection_incomplete,
            color: AppColors.orange0,
            background: AppColors.orange1,
          );
        }
        return _PaymentTagData(
          title: context.strings.delivery_not_collected,
          color: AppColors.red1,
          background: AppColors.red1.withValues(alpha: 0.10),
        );

      case 'FAILED':
      case 'PAYMENT_FAILED':
      case 'COLLECTION_FAILED':
        return _PaymentTagData(
          title: context.strings.order_collection_failed,
          color: AppColors.red1,
          background: AppColors.red1.withValues(alpha: 0.10),
        );

      case 'NOT_STARTED':
        return _PaymentTagData(
          title: context.strings.order_collection_not_started,
          color: AppColors.red1,
          background: AppColors.red1.withValues(alpha: 0.10),
        );

      default:
        return _PaymentTagData(
          title: context.strings.order_collection_status_unknown,
          color: AppColors.grey4,
          background: AppColors.grey5,
        );
    }
  }
}

class _PaymentTag extends StatelessWidget {
  const _PaymentTag({
    required this.title,
    required this.color,
    required this.background,
  });

  final String title;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Styles.textStyle11.copyWith(
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
