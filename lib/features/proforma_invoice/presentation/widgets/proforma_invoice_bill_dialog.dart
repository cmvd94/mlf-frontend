import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/utils/number_to_words_indian.dart';
import 'package:mlf_frontend/core/utils/bill_print_helper.dart';
import '../../domain/entities/proforma_invoice_entity.dart';

class ProformaInvoiceBillDialog extends StatelessWidget {
  final ProformaInvoiceEntity proformaInvoice;

  const ProformaInvoiceBillDialog({super.key, required this.proformaInvoice});

  static const String companyName = 'M L FABRIC';
  static const String companyAddress = '22/24 ELANGO NAGAR,3RD CROSS STREET,S.V.COLONY\nTirupur -641604';
  static const String companyGstin = '33AYQPV9246H2ZN';
  static const String companyPhone = '9626298790';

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
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    child: _buildBillContent(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.description, color: Colors.blue, size: 20),
          ),
          const SizedBox(width: 10),
          Text(
            'Proforma Invoice #${proformaInvoice.proformaInvoiceNumber}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryDark),
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: () {
              final html = _generateHtmlBill(proformaInvoice);
              BillPrintHelper.printBill(html);
            },
            icon: const Icon(Icons.print, size: 16),
            label: const Text('Print Proforma'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              elevation: 0,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBillContent() {
    final localDate = proformaInvoice.date.toLocal();
    final dateStr =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.black, width: 1.5)),
          ),
          child: const Text(
            'PROFORMA INVOICE',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.2),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Colors.black, width: 1.5)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SELLER:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    SizedBox(height: 4),
                    Text(companyName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(companyAddress, style: TextStyle(fontSize: 11)),
                    Text('GSTIN: $companyGstin', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    Text('Phone: $companyPhone', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PI No: ${proformaInvoice.proformaInvoiceNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    if (proformaInvoice.invoiceNo.isNotEmpty)
                      Text('Ref Inv: ${proformaInvoice.invoiceNo}', style: const TextStyle(fontSize: 11)),
                    Text('Date: $dateStr', style: const TextStyle(fontSize: 11)),
                    if (proformaInvoice.dcNo.isNotEmpty)
                      Text('DC No: ${proformaInvoice.dcNo}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 1, thickness: 1.5, color: Colors.black),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.black, width: 1.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('BUYER / CUSTOMER:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              const SizedBox(height: 4),
              Text(proformaInvoice.partyName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              if (proformaInvoice.partyAddress.isNotEmpty)
                Text(proformaInvoice.partyAddress, style: const TextStyle(fontSize: 11)),
              if (proformaInvoice.partyGstin.isNotEmpty)
                Text('GSTIN: ${proformaInvoice.partyGstin}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
              if (proformaInvoice.partyPhone.isNotEmpty)
                Text('Phone: ${proformaInvoice.partyPhone}', style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
        DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
          columnSpacing: 12,
          horizontalMargin: 8,
          columns: const [
            DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
            DataColumn(label: Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
            DataColumn(label: Text('HSN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
            DataColumn(label: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
            DataColumn(label: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
            DataColumn(label: Text('Per', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
            DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
          ],
          rows: List.generate(proformaInvoice.items.length, (idx) {
            final item = proformaInvoice.items[idx];
            return DataRow(
              cells: [
                DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 11))),
                DataCell(Text(item.itemName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                DataCell(Text(item.hsnCode.isNotEmpty ? item.hsnCode : '-', style: const TextStyle(fontSize: 11))),
                DataCell(Text('${item.billedQuantity.toStringAsFixed(2)} ${item.uomSymbol}', style: const TextStyle(fontSize: 11))),
                DataCell(Text('₹${item.rate.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11))),
                DataCell(Text(item.perSymbol.isNotEmpty ? item.perSymbol : '-', style: const TextStyle(fontSize: 11))),
                DataCell(Text('₹${item.amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
              ],
            );
          }),
        ),
        const Divider(height: 1, thickness: 1.5, color: Colors.black),
        Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Text(
                  'Amount in Words:\n${NumberToWordsIndian.convert(proformaInvoice.totalAmount)}',
                  style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ),
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Sub Total:'),
                        Text('₹ ${proformaInvoice.subTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (proformaInvoice.isGstBill) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('GST (${proformaInvoice.gstPercentage.toStringAsFixed(0)}%):'),
                          Text('₹ ${proformaInvoice.gstAmount.toStringAsFixed(2)}'),
                        ],
                      ),
                    ],
                    const Divider(color: Colors.black, thickness: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('₹ ${proformaInvoice.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1.2, color: Colors.black),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Customer Signature', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Text('For M L FABRIC\n\nAuthorized Signatory', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
            ],
          ),
        ),
      ],
    );
  }

  String _generateHtmlBill(ProformaInvoiceEntity pi) {
    final localDate = pi.date.toLocal();
    final dateStr =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';

    final itemsRows = pi.items.asMap().entries.map((entry) {
      final idx = entry.key + 1;
      final i = entry.value;
      return '''
        <tr>
          <td style="text-align:center;">$idx</td>
          <td><b>${i.itemName}</b></td>
          <td style="text-align:center;">${i.hsnCode}</td>
          <td style="text-align:right;">${i.billedQuantity.toStringAsFixed(2)} ${i.uomSymbol}</td>
          <td style="text-align:right;">₹${i.rate.toStringAsFixed(2)}</td>
          <td style="text-align:center;">${i.perSymbol}</td>
          <td style="text-align:right;"><b>₹${i.amount.toStringAsFixed(2)}</b></td>
        </tr>
      ''';
    }).join('');

    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="utf-8">
        <title>Proforma Invoice - ${pi.proformaInvoiceNumber}</title>
        <style>
          body { font-family: Arial, sans-serif; margin: 20px; font-size: 12px; }
          .container { border: 1.5px solid #000; }
          .title { text-align: center; font-size: 18px; font-weight: bold; padding: 10px; border-bottom: 1.5px solid #000; }
          .row { display: flex; }
          .col { flex: 1; padding: 10px; }
          .border-right { border-right: 1.5px solid #000; }
          .border-bottom { border-bottom: 1.5px solid #000; }
          table { width: 100%; border-collapse: collapse; }
          th, td { border: 1px solid #ccc; padding: 6px; }
          th { background: #f2f2f2; }
          .totals { display: flex; justify-content: flex-end; padding: 10px; }
          .totals table { width: 300px; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="title">PROFORMA INVOICE</div>
          <div class="row border-bottom">
            <div class="col border-right">
              <b>SELLER:</b><br>
              <b>$companyName</b><br>
              $companyAddress<br>
              GSTIN: $companyGstin<br>
              Phone: $companyPhone
            </div>
            <div class="col">
              <b>PI No:</b> ${pi.proformaInvoiceNumber}<br>
              <b>Date:</b> $dateStr<br>
              ${pi.invoiceNo.isNotEmpty ? '<b>Ref Inv:</b> ' + pi.invoiceNo + '<br>' : ''}
              ${pi.dcNo.isNotEmpty ? '<b>DC No:</b> ' + pi.dcNo + '<br>' : ''}
            </div>
          </div>
          <div class="row border-bottom">
            <div class="col">
              <b>BUYER / CUSTOMER:</b><br>
              <b>${pi.partyName}</b><br>
              ${pi.partyAddress}<br>
              ${pi.partyGstin.isNotEmpty ? 'GSTIN: ' + pi.partyGstin + '<br>' : ''}
              ${pi.partyPhone.isNotEmpty ? 'Phone: ' + pi.partyPhone + '<br>' : ''}
            </div>
          </div>
          <table>
            <thead>
              <tr>
                <th style="width:30px;">#</th>
                <th>Description</th>
                <th>HSN</th>
                <th>Qty</th>
                <th>Rate</th>
                <th>Per</th>
                <th>Amount</th>
              </tr>
            </thead>
            <tbody>
              $itemsRows
            </tbody>
          </table>
          <div class="totals border-bottom">
            <table>
              <tr><td>Sub Total:</td><td style="text-align:right;">₹${pi.subTotal.toStringAsFixed(2)}</td></tr>
              ${pi.isGstBill ? '<tr><td>GST (' + pi.gstPercentage.toStringAsFixed(0) + '%):</td><td style="text-align:right;">₹' + pi.gstAmount.toStringAsFixed(2) + '</td></tr>' : ''}
              <tr><td><b>Total Amount:</b></td><td style="text-align:right;"><b>₹${pi.totalAmount.toStringAsFixed(2)}</b></td></tr>
            </table>
          </div>
          <div style="padding: 10px;" class="border-bottom">
            <b>Amount in Words:</b> ${NumberToWordsIndian.convert(pi.totalAmount)}
          </div>
          <div class="row" style="padding: 20px 10px;">
            <div class="col">Customer Signature</div>
            <div class="col" style="text-align:right;">For M L FABRIC<br><br>Authorized Signatory</div>
          </div>
        </div>
      </body>
      </html>
    ''';
  }
}
