import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/utils/number_to_words_indian.dart';
import 'package:mlf_frontend/core/utils/bill_print_helper.dart';
import '../../domain/entities/purchase_order_entity.dart';

class PurchaseOrderBillDialog extends StatelessWidget {
  final PurchaseOrderEntity purchaseOrder;

  const PurchaseOrderBillDialog({super.key, required this.purchaseOrder});

  static const String companyName = 'M L FABRIC';
  static const String companyAddress = '22/24 ELANGO NAGAR,3RD CROSS STREET,S.V.COLONY\nTirupur -641604';
  static const String companyGstin = '33AYQPV9246H2ZN';
  static const String companyPhone = '9626298790';

  String get poNumber {
    if (purchaseOrder.poNumber.trim().isNotEmpty) return purchaseOrder.poNumber.trim();
    if (purchaseOrder.id.trim().isNotEmpty) {
      if (purchaseOrder.id.length >= 6) {
        return 'PO_${purchaseOrder.id.substring(purchaseOrder.id.length - 6).toUpperCase()}';
      }
      return purchaseOrder.id.trim();
    }
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 24,
        vertical: isMobile ? 8 : 24,
      ),
      backgroundColor: Colors.transparent,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 860, maxHeight: 920),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTopBar(context),
              const Divider(height: 1, thickness: 1),
              Expanded(
                child: Container(
                  color: Colors.grey.shade100,
                  padding: EdgeInsets.all(isMobile ? 8 : 16),
                  child: SingleChildScrollView(
                    child: Center(
                      child: _buildBillContent(),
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

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.assignment_outlined, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              purchaseOrder.isGstBill
                  ? 'Purchase Order Preview #$poNumber'
                  : 'Purchase Order (Estimation) #$poNumber',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            icon: const Icon(Icons.print, size: 18),
            label: const Text('Print / PDF'),
            onPressed: () => _printDocument(),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black54),
            tooltip: 'Close',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _printDocument() {
    final html = generateHtmlBill(purchaseOrder);
    BillPrintHelper.printBill(html);
  }

  Widget _buildBillContent() {
    final totalItems = purchaseOrder.items.length;
    const itemsPerPage = 15;
    final totalPages = (totalItems <= itemsPerPage) ? 1 : ((totalItems + itemsPerPage - 1) ~/ itemsPerPage);

    List<Widget> pages = [];
    for (int p = 1; p <= totalPages; p++) {
      final start = (p - 1) * itemsPerPage;
      final end = (p * itemsPerPage < totalItems) ? p * itemsPerPage : totalItems;
      final pageItems = purchaseOrder.items.sublist(start, end);
      final isLast = (p == totalPages);

      if (p > 1) {
        pages.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Page $p of $totalPages',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }

      pages.add(
        Container(
          constraints: const BoxConstraints(maxWidth: 800),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
              ),
            ],
          ),
          child: _buildSinglePage(p, totalPages, pageItems, isLastPage: isLast, itemIndexOffset: start),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: pages,
    );
  }

  Widget _buildSinglePage(
    int pageNum,
    int totalPages,
    List<PurchaseOrderItemEntity> pageItems, {
    required bool isLastPage,
    int itemIndexOffset = 0,
  }) {
    final localDate = purchaseOrder.date.toLocal();
    final dateStr =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';

    final subTotal = purchaseOrder.subTotal;
    final isTax = purchaseOrder.isGstBill;
    final totalAmount = purchaseOrder.totalAmount;
    final roundedTotal = totalAmount.roundToDouble();
    final roundOff = roundedTotal - totalAmount;
    final finalPayable = roundedTotal > 0 ? roundedTotal : totalAmount;
    final amountInWords = NumberToWordsIndian.convert(finalPayable);
    final titleSuffix = (totalPages > 1 && pageNum > 1) ? '(Page $pageNum)' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.black, width: 1.2)),
          ),
          child: Text(
            '${isTax ? 'PURCHASE ORDER' : 'PURCHASE ORDER (ESTIMATION)'}$titleSuffix',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: Colors.black,
            ),
          ),
        ),

        // Issuer / Consignor & Meta Block
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Issuer / Seller Detail (Left 55%) - Non-GST leaves empty
              Expanded(
                flex: 11,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 105),
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.black, width: 1.2),
                      bottom: BorderSide(color: Colors.black, width: 1.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isTax) ...[
                        const Text(
                          'ISSUER / COMPANY DETAIL :',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          companyName,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          companyAddress,
                          style: TextStyle(fontSize: 10, height: 1.25, color: Colors.black),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'GSTIN/UIN : $companyGstin',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        if (companyPhone.isNotEmpty)
                          Text(
                            'Phone: $companyPhone',
                            style: const TextStyle(fontSize: 10, color: Colors.black),
                          ),
                      ],
                    ],
                  ),
                ),
              ),

              // Order Meta Grid (Right 45%) - PO No & Dated side-by-side
              Expanded(
                flex: 9,
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.black, width: 1.2)),
                  ),
                  child: Column(
                    children: [
                      _buildMetaGridRow('PO No.', poNumber, 'Dated', dateStr),
                      _buildMetaGridRow('Purchase Type', purchaseOrder.purchaseTypeName, 'Delivery Note', ''),
                      _buildMetaGridRow('Supplier\'s Ref.', '', 'Other Reference(s)', '', isLast: true),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Supplier / Vendor & Delivery Meta Block
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Supplier Detail (Left 55%) - Non-GST shows only party name
              Expanded(
                flex: 11,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 105),
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.black, width: 1.2),
                      bottom: BorderSide(color: Colors.black, width: 1.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isTax) ...[
                        const Text(
                          'SUPPLIER / VENDOR DETAIL :',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 3),
                      ],
                      Text(
                        purchaseOrder.partyName,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      if (isTax) ...[
                        if (purchaseOrder.partyCode.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(
                            'Code: ${purchaseOrder.partyCode}',
                            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                          ),
                        ],
                        if (purchaseOrder.partyAddress.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            purchaseOrder.partyAddress,
                            style: const TextStyle(fontSize: 10, height: 1.25, color: Colors.black),
                          ),
                        ],
                        const SizedBox(height: 2),
                        const Text(
                          'STATE: TAMIL NADU',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black),
                        ),
                        if (purchaseOrder.partyGstin.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'GSTIN/UIN: ${purchaseOrder.partyGstin}',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                          ),
                        ],
                        if (purchaseOrder.partyPhone.isNotEmpty)
                          Text(
                            'Phone: ${purchaseOrder.partyPhone}',
                            style: const TextStyle(fontSize: 10, color: Colors.black),
                          ),
                      ],
                    ],
                  ),
                ),
              ),

              // Delivery Meta Grid (Right 45%)
              Expanded(
                flex: 9,
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.black, width: 1.2)),
                  ),
                  child: Column(
                    children: [
                      _buildMetaGridRow('Buyer\'s Order No.', '', 'Dated', ''),
                      _buildMetaGridRow(
                        'Delivery Godown',
                        purchaseOrder.companyGodownName,
                        'Godown Code',
                        isTax ? purchaseOrder.companyGodownCode : '',
                      ),
                      _buildMetaGridRow(
                        'Terms of Delivery',
                        '',
                        'Destination',
                        isTax ? purchaseOrder.companyGodownDistrict : '',
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Items Table Header
        Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.black, width: 1.2)),
          ),
          child: Row(
            children: [
              _buildColHeader('Sl\nNo.', width: 34, align: TextAlign.center),
              _buildColHeader('Description of Goods', flex: 7, align: TextAlign.left),
              _buildColHeader('DC #', width: 55, align: TextAlign.center),
              _buildColHeader('Lot #', width: 55, align: TextAlign.center),
              _buildColHeader('Actual Qty', width: 62, align: TextAlign.right),
              _buildColHeader('Billed Qty', width: 62, align: TextAlign.right),
              _buildColHeader('UOM', width: 44, align: TextAlign.center),
              _buildColHeader('UOM Qty', width: 58, align: TextAlign.right),
              _buildColHeader('Rate (₹)', width: 62, align: TextAlign.right),
              _buildColHeader('per', width: 36, align: TextAlign.center),
              _buildColHeader('Amount (₹)', width: 78, align: TextAlign.right, isLast: true),
            ],
          ),
        ),

        // Items Table Rows
        ...pageItems.asMap().entries.map((entry) {
          final idx = itemIndexOffset + entry.key + 1;
          final item = entry.value;

          return Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black12, width: 0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCell(idx.toString(), width: 34, align: TextAlign.center),
                Expanded(
                  flex: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                    decoration: const BoxDecoration(
                      border: Border(right: BorderSide(color: Colors.black, width: 0.8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.itemName.toUpperCase(),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        if (isTax && item.itemCode.isNotEmpty)
                          Text('Code: ${item.itemCode}', style: const TextStyle(fontSize: 9, color: Colors.black54)),
                      ],
                    ),
                  ),
                ),
                _buildCell(item.dcNo.isNotEmpty ? item.dcNo : '-', width: 55, align: TextAlign.center),
                _buildCell(item.lotNo.isNotEmpty ? item.lotNo : '-', width: 55, align: TextAlign.center),
                _buildCell(item.actualQuantity.toStringAsFixed(2), width: 62, align: TextAlign.right),
                _buildCell(item.billedQuantity.toStringAsFixed(2), width: 62, align: TextAlign.right, isBold: true),
                _buildCell(item.uomSymbol.isNotEmpty ? item.uomSymbol : '-', width: 44, align: TextAlign.center),
                _buildCell(item.uomQuantity.toStringAsFixed(2), width: 58, align: TextAlign.right),
                _buildCell(item.rate.toStringAsFixed(2), width: 62, align: TextAlign.right),
                _buildCell(item.perSymbol.isNotEmpty ? item.perSymbol : 'kg', width: 36, align: TextAlign.center),
                _buildCell(item.amount.toStringAsFixed(2), width: 78, align: TextAlign.right, isBold: true, isLast: true),
              ],
            ),
          );
        }),

        // Empty space with continuous vertical column borders to fit A4 layout
        _buildFillerArea(pageItems.length, hasContinued: !isLastPage),

        if (!isLastPage) ...[
          // Intermediate Page Footer: continued ... & bottom note
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            alignment: Alignment.centerRight,
            child: const Text(
              'continued ...',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.black, width: 0.8)),
            ),
            alignment: Alignment.center,
            child: const Text(
              'This is a Computer Generated Document',
              style: TextStyle(fontSize: 9.5, color: Colors.black54),
            ),
          ),
        ] else ...[
          // Totals Box
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black, width: 1.2)),
            ),
            padding: const EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Amount in Words:',
                        style: TextStyle(fontSize: 9, fontStyle: FontStyle.italic, color: Colors.black87),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        amountInWords,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      if (purchaseOrder.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Notes: ${purchaseOrder.notes}',
                          style: const TextStyle(fontSize: 9.5, color: Colors.black87),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  flex: 9,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(child: Text('Sub Total:', style: TextStyle(fontSize: 12))),
                          Text('₹ ${subTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      if (isTax) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'GST (${purchaseOrder.gstPercentage.toStringAsFixed(0)}%):',
                                style: const TextStyle(fontSize: 11, color: AppColors.primary),
                              ),
                            ),
                            Text('₹ ${purchaseOrder.gstAmount.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 11, color: AppColors.primary)),
                          ],
                        ),
                      ],
                      if (roundOff.abs() > 0.001) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Expanded(child: Text('Round Off:', style: TextStyle(fontSize: 11))),
                            Text('${roundOff > 0 ? "+" : ""}₹ ${roundOff.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                      ],
                      const Divider(height: 10, thickness: 1, color: Colors.black),
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Grand Total:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                          Text(
                            '₹ ${finalPayable.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Signatures Footer
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 11,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      border: Border(right: BorderSide(color: Colors.black, width: 1.2)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Supplier / Vendor Acceptance',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        SizedBox(height: 30),
                        Text(
                          'Authorized Signature',
                          style: TextStyle(fontSize: 9.5, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 9,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isTax ? 'For $companyName' : '',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          'Authorised Signatory',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom computer note
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.black, width: 0.8)),
            ),
            alignment: Alignment.center,
            child: const Text(
              'This is a Computer Generated Document',
              style: TextStyle(fontSize: 9.5, color: Colors.black54),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetaGridRow(String label1, String val1, String label2, String val2, {bool isLast = false}) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black, width: isLast ? 0 : 0.8)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Colors.black, width: 0.8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label1, style: const TextStyle(fontSize: 9, color: Colors.black87)),
                    const SizedBox(height: 2),
                    Text(
                      val1,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.black),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label2, style: const TextStyle(fontSize: 9, color: Colors.black87)),
                    const SizedBox(height: 2),
                    Text(
                      val2,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.black),
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildColHeader(String text, {double? width, int? flex, required TextAlign align, bool isLast = false}) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(
          right: BorderSide(color: Colors.black, width: isLast ? 0 : 0.8),
        ),
      ),
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : align == TextAlign.right
              ? Alignment.centerRight
              : Alignment.center,
      child: Text(
        text,
        textAlign: align,
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.black),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(flex: flex ?? 1, child: child);
  }

  Widget _buildCell(String text, {double? width, int? flex, required TextAlign align, bool isBold = false, bool isLast = false}) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.black, width: isLast ? 0 : 0.8),
        ),
      ),
      alignment: align == TextAlign.left
          ? Alignment.centerLeft
          : align == TextAlign.right
              ? Alignment.centerRight
              : Alignment.center,
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: 11,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: Colors.black,
        ),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(flex: flex ?? 1, child: child);
  }

  Widget _buildEmptyCol({double? width, int? flex, bool isLast = false}) {
    final border = Border(
      right: BorderSide(color: Colors.black, width: isLast ? 0 : 0.8),
    );
    if (width != null) {
      return Container(
        width: width,
        decoration: BoxDecoration(border: border),
      );
    }
    return Expanded(
      flex: flex ?? 1,
      child: Container(
        decoration: BoxDecoration(border: border),
      ),
    );
  }

  Widget _buildFillerArea(int itemCount, {bool hasContinued = false}) {
    final targetHeight = hasContinued ? 300.0 : 400.0;
    final usedHeight = itemCount * 24.0;
    final fillerHeight = (targetHeight - usedHeight).clamp(20.0, 420.0);

    return SizedBox(
      height: fillerHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildEmptyCol(width: 34),
          _buildEmptyCol(flex: 7),
          _buildEmptyCol(width: 55),
          _buildEmptyCol(width: 55),
          _buildEmptyCol(width: 62),
          _buildEmptyCol(width: 62),
          _buildEmptyCol(width: 44),
          _buildEmptyCol(width: 58),
          _buildEmptyCol(width: 62),
          _buildEmptyCol(width: 36),
          _buildEmptyCol(width: 78, isLast: true),
        ],
      ),
    );
  }

  static String generateHtmlBill(PurchaseOrderEntity po) {
    final localDate = po.date.toLocal();
    final dateStr =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';
    final isTax = po.isGstBill;
    final poNum = po.poNumber.isNotEmpty ? po.poNumber : po.id;

    final subTotal = po.subTotal;
    final totalAmount = po.totalAmount;
    final roundedTotal = totalAmount.roundToDouble();
    final roundOff = roundedTotal - totalAmount;
    final finalPayable = roundedTotal > 0 ? roundedTotal : totalAmount;
    final amountWords = NumberToWordsIndian.convert(finalPayable);

    final totalItems = po.items.length;
    const itemsPerPage = 15;
    final totalPages = (totalItems <= itemsPerPage) ? 1 : ((totalItems + itemsPerPage - 1) ~/ itemsPerPage);

    List<String> pagesHtml = [];

    for (int p = 1; p <= totalPages; p++) {
      final start = (p - 1) * itemsPerPage;
      final end = (p * itemsPerPage < totalItems) ? p * itemsPerPage : totalItems;
      final pageItems = po.items.sublist(start, end);
      final isLast = (p == totalPages);
      final titleSuffix = (totalPages > 1 && p > 1) ? '(Page $p)' : '';

      final rowsHtml = pageItems.asMap().entries.map((entry) {
        final idx = start + entry.key + 1;
        final it = entry.value;
        return '''
        <tr>
          <td style="text-align: center; border-right: 1px solid #000; padding: 4px;">$idx</td>
          <td style="text-align: left; border-right: 1px solid #000; padding: 4px; font-weight: bold;">
            ${it.itemName.toUpperCase()}
            ${isTax && it.itemCode.isNotEmpty ? '<br><span style="font-size: 9px; color: #555;">Code: ' + it.itemCode + '</span>' : ''}
          </td>
          <td style="text-align: center; border-right: 1px solid #000; padding: 4px;">${it.dcNo.isNotEmpty ? it.dcNo : '-'}</td>
          <td style="text-align: center; border-right: 1px solid #000; padding: 4px;">${it.lotNo.isNotEmpty ? it.lotNo : '-'}</td>
          <td style="text-align: right; border-right: 1px solid #000; padding: 4px;">${it.actualQuantity.toStringAsFixed(2)}</td>
          <td style="text-align: right; border-right: 1px solid #000; padding: 4px; font-weight: bold;">${it.billedQuantity.toStringAsFixed(2)}</td>
          <td style="text-align: center; border-right: 1px solid #000; padding: 4px;">${it.uomSymbol.isNotEmpty ? it.uomSymbol : '-'}</td>
          <td style="text-align: right; border-right: 1px solid #000; padding: 4px;">${it.uomQuantity.toStringAsFixed(2)}</td>
          <td style="text-align: right; border-right: 1px solid #000; padding: 4px;">${it.rate.toStringAsFixed(2)}</td>
          <td style="text-align: center; border-right: 1px solid #000; padding: 4px;">${it.perSymbol.isNotEmpty ? it.perSymbol : 'kg'}</td>
          <td style="text-align: right; padding: 4px; font-weight: bold;">${it.amount.toStringAsFixed(2)}</td>
        </tr>
        ''';
      }).join('\n');

      final pageBody = '''
  <div class="invoice-page">
    <div>
      <div class="header-title">${isTax ? 'PURCHASE ORDER' : 'PURCHASE ORDER (ESTIMATION)'}$titleSuffix</div>

      <div class="flex-row border-bottom">
        <div class="seller-box border-right">
          ${isTax ? '''
          <div style="font-weight: bold;">ISSUER / COMPANY DETAIL :</div>
          <div style="font-size: 12px; font-weight: bold; margin-top: 2px;">$companyName</div>
          <div style="white-space: pre-line; margin-top: 2px;">$companyAddress</div>
          <div style="font-weight: bold; margin-top: 2px;">GSTIN/UIN : $companyGstin</div>
          <div>Phone: $companyPhone</div>
          ''' : ''}
        </div>
        <div class="meta-box">
          <div class="meta-row">
            <div class="meta-cell"><span class="meta-label">PO No.</span><br><span class="meta-val">$poNum</span></div>
            <div class="meta-cell"><span class="meta-label">Dated</span><br><span class="meta-val">$dateStr</span></div>
          </div>
          <div class="meta-row">
            <div class="meta-cell"><span class="meta-label">Purchase Type</span><br><span class="meta-val">${po.purchaseTypeName}</span></div>
            <div class="meta-cell"><span class="meta-label">Delivery Note</span><br><span class="meta-val"></span></div>
          </div>
          <div class="meta-row">
            <div class="meta-cell"><span class="meta-label">Supplier's Ref.</span><br><span class="meta-val"></span></div>
            <div class="meta-cell"><span class="meta-label">Other Reference(s)</span><br><span class="meta-val"></span></div>
          </div>
        </div>
      </div>

      <div class="flex-row border-bottom">
        <div class="buyer-box border-right">
          ${isTax ? '<div style="font-weight: bold;">SUPPLIER / VENDOR DETAIL :</div>' : ''}
          <div style="font-size: 12px; font-weight: bold; margin-top: 2px;">${po.partyName}</div>
          ${isTax ? '''
          ${po.partyCode.isNotEmpty ? '<div style="font-size: 10px; color: #555;">Code: ' + po.partyCode + '</div>' : ''}
          ${po.partyAddress.isNotEmpty ? '<div style="margin-top: 2px;">' + po.partyAddress + '</div>' : ''}
          <div style="margin-top: 2px;">STATE: TAMIL NADU</div>
          ${po.partyGstin.isNotEmpty ? '<div style="font-weight: bold; margin-top: 2px;">GSTIN/UIN: ' + po.partyGstin + '</div>' : ''}
          ${po.partyPhone.isNotEmpty ? '<div>Phone: ' + po.partyPhone + '</div>' : ''}
          ''' : ''}
        </div>
        <div class="meta-box">
          <div class="meta-row">
            <div class="meta-cell"><span class="meta-label">Buyer's Order No.</span><br><span class="meta-val"></span></div>
            <div class="meta-cell"><span class="meta-label">Dated</span><br><span class="meta-val"></span></div>
          </div>
          <div class="meta-row">
            <div class="meta-cell"><span class="meta-label">Delivery Godown</span><br><span class="meta-val">${po.companyGodownName}</span></div>
            <div class="meta-cell"><span class="meta-label">Godown Code</span><br><span class="meta-val">${isTax ? po.companyGodownCode : ''}</span></div>
          </div>
          <div class="meta-row">
            <div class="meta-cell"><span class="meta-label">Terms of Delivery</span><br><span class="meta-val"></span></div>
            <div class="meta-cell"><span class="meta-label">Destination</span><br><span class="meta-val">${isTax ? po.companyGodownDistrict : ''}</span></div>
          </div>
        </div>
      </div>
    </div>

    <div class="items-container">
      <table class="items-table">
        <thead>
          <tr>
            <th style="width: 30px;">Sl No.</th>
            <th>Description of Goods</th>
            <th style="width: 55px;">DC #</th>
            <th style="width: 55px;">Lot #</th>
            <th style="width: 60px;">Actual Qty</th>
            <th style="width: 60px;">Billed Qty</th>
            <th style="width: 44px;">UOM</th>
            <th style="width: 55px;">UOM Qty</th>
            <th style="width: 60px;">Rate (₹)</th>
            <th style="width: 36px;">per</th>
            <th style="width: 75px;">Amount (₹)</th>
          </tr>
        </thead>
        <tbody>
          $rowsHtml
          <tr class="fill-row" style="height: 100%;">
            <td style="border-right: 1px solid #000;">&nbsp;</td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td style="border-right: 1px solid #000;"></td>
            <td></td>
          </tr>
        </tbody>
      </table>
    </div>

    <div>
      ${!isLast ? '''
      <div style="text-align: right; padding: 6px 12px; font-style: italic; font-weight: bold; font-size: 11px;">
        continued ...
      </div>
      <div style="text-align: center; padding: 4px; font-size: 9.5px; border-top: 0.8px solid #000; color: #555;">
        This is a Computer Generated Document
      </div>
      ''' : '''
      <div class="flex-row totals-area border-bottom">
        <div style="width: 55%; padding-right: 12px;">
          <div style="font-size: 9px; font-style: italic;">Amount in Words:</div>
          <div style="font-weight: bold; margin-top: 2px;">$amountWords</div>
          ${po.notes.isNotEmpty ? '<div style="margin-top: 6px; font-size: 9.5px;">Notes: ' + po.notes + '</div>' : ''}
        </div>
        <div style="width: 45%;">
          <div style="display: flex; justify-content: space-between; margin-bottom: 2px;">
            <span>Sub Total:</span>
            <strong>₹ ${subTotal.toStringAsFixed(2)}</strong>
          </div>
          ${isTax ? '''
          <div style="display: flex; justify-content: space-between; margin-bottom: 2px; color: #1a56db;">
            <span>GST (${po.gstPercentage.toStringAsFixed(0)}%):</span>
            <span>₹ ${po.gstAmount.toStringAsFixed(2)}</span>
          </div>
          ''' : ''}
          ${roundOff.abs() > 0.001 ? '''
          <div style="display: flex; justify-content: space-between; margin-bottom: 2px;">
            <span>Round Off:</span>
            <span>${roundOff > 0 ? "+" : ""}₹ ${roundOff.toStringAsFixed(2)}</span>
          </div>
          ''' : ''}
          <div style="border-top: 1px solid #000; padding-top: 4px; display: flex; justify-content: space-between; font-weight: bold; font-size: 12px;">
            <span>Grand Total:</span>
            <span>₹ ${finalPayable.toStringAsFixed(2)}</span>
          </div>
        </div>
      </div>

      <div class="footer-box">
        <div class="acceptance-box">
          <div><strong>Supplier / Vendor Acceptance</strong></div>
          <div style="margin-top: 35px;">Authorized Signature</div>
        </div>
        <div class="signatory">
          <div>${isTax ? 'For ' + companyName : ''}</div>
          <div style="margin-top: 35px; font-weight: bold;">Authorised Signatory</div>
        </div>
      </div>

      <div style="text-align: center; padding: 4px; font-size: 9.5px; border-top: 0.8px solid #000; color: #555;">
        This is a Computer Generated Document
      </div>
      '''}
    </div>
  </div>
      ''';

      pagesHtml.add(pageBody);
    }

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>${isTax ? 'Purchase Order' : 'PO Estimation'} - $poNum</title>
  <style>
    @page {
      size: A4 portrait;
      margin: 8mm;
    }
    * {
      box-sizing: border-box;
      -webkit-print-color-adjust: exact !important;
      print-color-adjust: exact !important;
    }
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      background: #fff;
      font-family: Arial, Helvetica, sans-serif;
      font-size: 11.5px;
      color: #000;
    }
    .invoice-page {
      width: 100%;
      height: 275mm;
      max-height: 275mm;
      box-sizing: border-box;
      border: 1.5px solid #000;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      page-break-after: always;
      page-break-inside: avoid;
      margin-bottom: 20px;
    }
    .invoice-page:last-child {
      page-break-after: avoid;
      margin-bottom: 0;
    }
    @media print {
      body {
        margin: 0;
        padding: 0;
      }
      .invoice-page {
        height: 275mm !important;
        min-height: 275mm !important;
        max-height: 275mm !important;
        margin-bottom: 0 !important;
      }
      .items-container {
        flex: 1 1 auto !important;
        display: flex !important;
        flex-direction: column !important;
      }
      table.items-table {
        width: 100% !important;
        height: 100% !important;
        border-collapse: collapse !important;
      }
    }
    @media screen {
      body {
        padding: 12px;
        background: #f0f0f0;
      }
      .invoice-page {
        width: 210mm;
        max-width: 800px;
        min-height: 275mm;
        margin: 0 auto 20px auto;
        background: #fff;
      }
      .items-container {
        flex: 1 1 auto;
        display: flex;
        flex-direction: column;
        min-height: 380px;
      }
      table.items-table {
        width: 100%;
        height: 100%;
        border-collapse: collapse;
      }
    }
    .header-title {
      text-align: center;
      font-size: 14px;
      font-weight: bold;
      border-bottom: 1.5px solid #000;
      padding: 5px 0;
      letter-spacing: 0.5px;
    }
    .flex-row {
      display: flex;
      width: 100%;
    }
    .border-bottom {
      border-bottom: 1.5px solid #000;
    }
    .border-right {
      border-right: 1.5px solid #000;
    }
    .seller-box, .buyer-box {
      width: 55%;
      min-height: 105px;
      padding: 6px 8px;
      box-sizing: border-box;
      display: flex;
      flex-direction: column;
    }
    .meta-box {
      width: 45%;
      box-sizing: border-box;
      display: flex;
      flex-direction: column;
    }
    .meta-row {
      display: flex;
      flex: 1;
      min-height: 35px;
      border-bottom: 1px solid #000;
    }
    .meta-row:last-child {
      border-bottom: none;
    }
    .meta-cell {
      flex: 1;
      padding: 3px 6px;
      box-sizing: border-box;
    }
    .meta-cell:first-child {
      border-right: 1px solid #000;
    }
    .meta-label {
      font-size: 9px;
      color: #333;
    }
    .meta-val {
      font-size: 11.5px;
      font-weight: bold;
    }
    table.items-table {
      width: 100%;
      border-collapse: collapse;
    }
    table.items-table th {
      border-top: 1.5px solid #000;
      border-bottom: 1.5px solid #000;
      border-right: 1px solid #000;
      padding: 5px 3px;
      font-size: 10px;
      background: #f5f5f5;
    }
    table.items-table th:last-child {
      border-right: none;
    }
    table.items-table td {
      font-size: 11px;
    }
    .totals-area {
      padding: 6px 8px;
    }
    .footer-box {
      display: flex;
      min-height: 75px;
    }
    .acceptance-box {
      width: 55%;
      padding: 6px;
      border-right: 1.5px solid #000;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      font-size: 9.5px;
    }
    .signatory {
      width: 45%;
      padding: 6px;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      text-align: right;
      font-size: 10px;
    }
  </style>
</head>
<body>
  ${pagesHtml.join('\n')}
  <script>
    window.onload = function() {
      setTimeout(function() {
        window.print();
      }, 300);
    };
  </script>
</body>
</html>
    ''';
  }
}
