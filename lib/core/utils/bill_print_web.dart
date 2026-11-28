// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

void printBillHtml(String htmlContent) {
  try {
    final existing = html.document.getElementById('__print_bill_iframe__');
    existing?.remove();

    final iframe = html.IFrameElement()
      ..id = '__print_bill_iframe__'
      ..style.position = 'fixed'
      ..style.left = '-10000px'
      ..style.top = '-10000px'
      ..style.width = '1000px'
      ..style.height = '1000px'
      ..style.border = '0'
      ..style.opacity = '0'
      ..style.pointerEvents = 'none';

    html.document.body?.children.add(iframe);

    final win = iframe.contentWindow;
    if (win != null) {
      final doc = (win as dynamic).document;
      doc.open();
      doc.write(htmlContent);
      doc.close();

      Future.delayed(const Duration(milliseconds: 300), () {
        try {
          (win as dynamic).focus();
          (win as dynamic).print();
        } catch (_) {
          _openPrintTab(htmlContent);
        }
        Future.delayed(const Duration(seconds: 3), () {
          iframe.remove();
        });
      });
    } else {
      _openPrintTab(htmlContent);
    }
  } catch (e) {
    _openPrintTab(htmlContent);
  }
}

void _openPrintTab(String htmlContent) {
  try {
    final blob = html.Blob([htmlContent], 'text/html');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final dynamic printWin = html.window.open(url, '_blank');
    Future.delayed(const Duration(milliseconds: 500), () {
      try {
        printWin?.focus();
        printWin?.print();
      } catch (_) {}
    });
  } catch (_) {
    html.window.print();
  }
}
