import 'dart:io';
import 'dart:ui';
import 'package:nserp/src/model/incomeproductmodel/get_income_model.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'dart:math' as math;
import 'package:path_provider/path_provider.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:pdf/pdf.dart';
class DashedRect extends StatelessWidget {
  final Color color;
  final double strokeWidth;
  final double gap;

  const DashedRect(
      {super.key, this.color = Colors.black, this.strokeWidth = 1.0, this.gap = 5.0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(strokeWidth / 2),
      child: CustomPaint(
        painter: DashRectPainter(color: color, strokeWidth: strokeWidth, gap: gap),
      ),
    );
  }
}
class DashRectPainter extends CustomPainter {
  double strokeWidth;
  Color color;
  double gap;

  DashRectPainter(
      {this.strokeWidth = 5.0, this.color = Colors.red, this.gap = 5.0});

  @override
  void paint(Canvas canvas, Size size) {
    Paint dashedPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    double x = size.width;
    double y = size.height;

    Path topPath = getDashedPath(
      a: const math.Point(0, 0),
      b: math.Point(x, 0),
      gap: gap,
    );

    Path rightPath = getDashedPath(
      a: math.Point(x, 0),
      b: math.Point(x, y),
      gap: gap,
    );

    Path bottomPath = getDashedPath(
      a: math.Point(0, y),
      b: math.Point(x, y),
      gap: gap,
    );

    Path leftPath = getDashedPath(
      a: const math.Point(0, 0),
      b: math.Point(0.001, y),
      gap: gap,
    );

    canvas.drawPath(topPath, dashedPaint);
    canvas.drawPath(rightPath, dashedPaint);
    canvas.drawPath(bottomPath, dashedPaint);
    canvas.drawPath(leftPath, dashedPaint);
  }

  Path getDashedPath({
    required math.Point<double> a,
    required math.Point<double> b,
    required gap,
  }) {
    Size size = Size(b.x - a.x, b.y - a.y);
    Path path = Path();
    path.moveTo(a.x, a.y);
    bool shouldDraw = true;
    math.Point currentPoint = math.Point(a.x, a.y);

    num radians = math.atan(size.height / size.width);

    num dx = math.cos(radians) * gap < 0
        ? math.cos(radians) * gap * -1
        : math.cos(radians) * gap;

    num dy = math.sin(radians) * gap < 0
        ? math.sin(radians) * gap * -1
        : math.sin(radians) * gap;

    while (currentPoint.x <= b.x && currentPoint.y <= b.y) {
      shouldDraw
          ? path.lineTo(currentPoint.x.toDouble(), currentPoint.y.toDouble())
          : path.moveTo(currentPoint.x.toDouble(), currentPoint.y.toDouble());
      shouldDraw = !shouldDraw;
      currentPoint = math.Point(
        currentPoint.x + dx,
        currentPoint.y + dy,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}

class Keys {
  static final GlobalKey<ScaffoldState> myWidgetStateKey =
  GlobalKey<ScaffoldState>();
}

class GlassMorphism extends StatelessWidget {
  const GlassMorphism(
      {Key? key,
        required this.child,
        required this.blur,
        required this.opacity,
        required this.color,
        this.borderRadius})
      : super(key: key);
  final Widget child;
  final double blur;
  final double opacity;
  final Color color;
  final BorderRadius? borderRadius;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
              color: color.withOpacity(opacity), borderRadius: borderRadius),
          child: child,
        ),
      ),
    );
  }
}
class Utils{
  Future<void> printReceipt(OrderResult products,BuildContext context) async {
    int totalPrice = 0;
    double totalPriceS = 0;
    final String printerIp = CacheService.getIpAddress();
    final int printerPort = 9100;
    try {
      final Socket socket = await Socket.connect(printerIp, printerPort);
      print('Printerga ulandi: $printerIp:$printerPort');
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm80, profile);
      List<int> bytes = [];
      bytes += generator.setStyles(const PosStyles(codeTable: 'CP866'));
      bytes += generator.text('XARID CHEKI', styles: const PosStyles(align: PosAlign.center, bold: true));
      bytes += generator.text("Hujjat raqami ${products.ndoc}", styles: const PosStyles(bold: false));
      bytes += generator.text('Xaridor: ${transliterate(products.name)}');
      bytes += generator.text('Sana: ${products.vaqt.toString()}');
      bytes += generator.text('Manzil: ${transliterate(products.clientAddress)}');
      bytes += generator.text('Tel: ${products.clientPhone}');
      bytes += generator.text('Agent: ${transliterate(CacheService.getName())}');
      bytes += generator.text('Ombor nomi: ${transliterate(CacheService.getIdSklName())}');
      bytes += generator.hr();
      // bytes += generator.row([
      //   PosColumn(text: 'Qoldiq qarzi', width: 4, styles: const PosStyles(bold: true)),
      //   PosColumn(text: '${products.osKS} \$', width: 4, styles: const PosStyles(bold: true,align: PosAlign.right)),
      //   PosColumn(text: '${products.osK} so\'m', width: 4, styles: const PosStyles(bold: true,align: PosAlign.right)),
      // ]);
      // bytes += generator.hr();
      bytes += generator.row([
        PosColumn(text: 'T/r', width: 1, styles: const PosStyles(bold: true)),
        PosColumn(text: 'Nomi', width: 3, styles: const PosStyles(bold: true,align: PosAlign.center)),
        PosColumn(text: 'Soni', width: 2, styles: const PosStyles(bold: true,align: PosAlign.center)),
        PosColumn(text: 'Narxi', width: 3, styles: const PosStyles(bold: true,align: PosAlign.center)),
        PosColumn(text: 'Summa', width: 3, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.hr();
      for (var i = 0; i < products.sklRsTov.length; i++) {
        if (products.sklRsTov[i].snarhi == 0) {
          totalPriceS += products.sklRsTov[i].snarhiS;
        } else {
          totalPrice += products.sklRsTov[i].snarhi.toInt();
        }
        var item = products.sklRsTov[i];
        String cleanName = transliterate(item.name);
        bytes += generator.row([
          PosColumn(text: '${i + 1}', width: 1),
          PosColumn(text: cleanName, width: 3),
          PosColumn(text: "${item.soni}", width: 2,styles: const PosStyles(align: PosAlign.center)),
          item.snarhi.toString()=='0'
              ? PosColumn(text: priceFormat(item.snarhiS), width: 3,styles: const PosStyles(align: PosAlign.right))
              : PosColumn(text: priceFormat(item.snarhi.toInt()), width: 3,styles: const PosStyles(align: PosAlign.right)),
          item.ssmS.toString()=='0'
              ? PosColumn(text: priceFormat(item.ssm.toInt()), width: 3,styles: const PosStyles(bold: true,align: PosAlign.right))
              : PosColumn(text: priceFormat(item.ssmS), width: 3,styles: const PosStyles(bold: true,align: PosAlign.right)),
        ]);
        bytes += generator.hr();
      }
      bytes += generator.row([
        PosColumn(text: "Jami so'm", width: 5, styles: const PosStyles(bold: true,fontType: PosFontType.fontA,)),
        PosColumn(text: priceFormat(totalPrice), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.row([
        PosColumn(text: "Jami valyuta", width: 5, styles: const PosStyles(bold: true)),
        PosColumn(text: priceFormat(totalPriceS), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.row([
        PosColumn(text: "Jami qarzi so'm", width: 5, styles: const PosStyles(bold: true,fontType: PosFontType.fontA,)),
        PosColumn(text: priceFormat(products.osK.toInt()), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.row([
        PosColumn(text: "Jami qarzi valyuta", width: 5, styles: const PosStyles(bold: true,fontType: PosFontType.fontA,)),
        PosColumn(text: priceFormat(products.osKS), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.text("TO'LOVLAR", styles: const PosStyles(align: PosAlign.center, bold: true));
      bytes += generator.row([
        PosColumn(text: "To'lov naqd", width: 5, styles: const PosStyles(bold: true)),
        PosColumn(text: priceFormat(products.tlNaqd), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.row([
        PosColumn(text: "To'lov valyuta", width: 5, styles: const PosStyles(bold: true)),
        PosColumn(text: priceFormat(products.tlVal), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.row([
        PosColumn(text: "To'lov bank", width: 5, styles: const PosStyles(bold: true)),
        PosColumn(text: priceFormat(products.tlBank), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.row([
        PosColumn(text: "To'lov karta", width: 5, styles: const PosStyles(bold: true)),
        PosColumn(text: priceFormat(products.tlKarta), width: 7, styles: const PosStyles(bold: true,align: PosAlign.right)),
      ]);
      bytes += generator.feed(2);
      bytes += generator.cut();
      socket.add(bytes);
      await socket.flush();
      await socket.close();
      ToastDialog.showSuccessToast(context, "${products.ndoc} Raqamli Chek chiqarildi");
    } catch (e) {
      ToastDialog.showErrorToast(context, e.toString(), 0);
    }
  }
  String transliterate(String input) {
    const replacements = {
      'А': 'A', 'Б': 'B', 'В': 'V', 'Г': 'G', 'Д': 'D', 'Е': 'E', 'Ё': 'Yo',
      'Ж': 'Zh', 'З': 'Z', 'И': 'I', 'Й': 'Y', 'К': 'K', 'Л': 'L', 'М': 'M',
      'Н': 'N', 'О': 'O', 'П': 'P', 'Р': 'R', 'С': 'S', 'Т': 'T', 'У': 'U',
      'Ф': 'F', 'Х': 'Kh', 'Ц': 'Ts', 'Ч': 'Ch', 'Ш': 'Sh', 'Щ': 'Sch', 'Ъ': '',
      'Ы': 'Y', 'Ь': '', 'Э': 'E', 'Ю': 'Yu', 'Я': 'Ya',
      'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'ё': 'yo',
      'ж': 'zh', 'з': 'z', 'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l', 'м': 'm',
      'н': 'n', 'о': 'o', 'п': 'p', 'р': 'r', 'с': 's', 'т': 't', 'у': 'u',
      'ф': 'f', 'х': 'kh', 'ц': 'ts', 'ч': 'ch', 'ш': 'sh', 'щ': 'sch', 'ъ': '',
      'ы': 'y', 'ь': '', 'э': 'e', 'ю': 'yu', 'я': 'ya',
    };

    return input.split('').map((char) => replacements[char] ?? char).join();
  }

  Future<pw.Font> loadFont(String path) async {
    final fontData = await rootBundle.load(path);
    return pw.Font.ttf(fontData);
  }
  Future<void> createPdf(OrderResult data) async {
    final ttf = await loadFont('assets/fonts/OpenSans.ttf');
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.standard,
        build: (context) {
          return [
            pw.Text(
              '№: ${data.ndoc}',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, font: ttf),
            ),
            pw.Text(
              'Sana: ${DateFormat('yyyy-MM-dd').format(data.sana)}',
              style: pw.TextStyle(fontSize: 12, font: ttf),
            ),
            pw.Text(
              'Xaridor: ${data.name}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Sana: ${data.vaqt}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Manzil: ${data.clientAddress}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Tel: ${data.clientPhone}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Agent: ${data.staff}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Ombor nomi: ${CacheService.getIdSklName()}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(0.5), // T/r
                1: const pw.FlexColumnWidth(5), // Nomi
                2: const pw.FlexColumnWidth(1), // s/n
                3: const pw.FlexColumnWidth(2), // Narxi
                4: const pw.FlexColumnWidth(2), // Summa
              },
              children: [
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('№', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf,),textAlign: pw.TextAlign.center),
                    pw.Text('Nomi', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text('Soni', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text('Narxi', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text('Summa', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
                // Data rows
                ...data.sklRsTov.map((item) {
                  return pw.TableRow(
                    verticalAlignment: pw.TableCellVerticalAlignment.middle,
                    children: [
                      pw.Text((data.sklRsTov.indexOf(item) + 1).toString(), style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                      pw.Text("  ${item.name}", style: pw.TextStyle(font: ttf),),
                      pw.Text(item.soni.toString(), style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                      item.snarhi ==0?pw.Text('${priceFormat(item.snarhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.snarhi.toInt())} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                      item.snarhi ==0?pw.Text('${priceFormat(item.soni * item.snarhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.soni * item.snarhi.toInt())} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    ],
                  );
                }).toList(),
              ],
            ),
            pw.Table(
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(5.1),
                2: const pw.FlexColumnWidth(5),
              },
              children: [
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Jami summa:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontBold: pw.Font.timesBold(), font: ttf,),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.sm.toInt())} so'm", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontBold: pw.Font.timesBold(),font: ttf),textAlign: pw.TextAlign.center,),
                    pw.Text("${priceFormat(data.smS)} \$", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontBold: pw.Font.timesBold(),font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
              ],
            ),
            pw.Table(
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(5.1),
                2: const pw.FlexColumnWidth(5),
              },
              children: [
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Qarzi:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontBold: pw.Font.timesBold(), font: ttf,),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.osK.toInt())} so'm", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.osKS)} \$", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              border: pw.TableBorder.all(),
              children: [
                // Header row
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text("To'lov turi", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf,),textAlign: pw.TextAlign.center),
                    pw.Text("To'lov summasi", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
                // Data rows
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Naqd', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.tlNaqd)} so'm", style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    // item.snarhi ==0?pw.Text('${priceFormat(item.soni * item.snarhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.soni * item.snarhi)} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Valyuta', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.tlVal)} \$", style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    // item.snarhi ==0?pw.Text('${priceFormat(item.soni * item.snarhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.soni * item.snarhi)} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Platik', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.tlKarta)} so'm", style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    // item.snarhi ==0?pw.Text('${priceFormat(item.soni * item.snarhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.soni * item.snarhi)} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Bank', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.tlBank)} so'm", style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                    // item.snarhi ==0?pw.Text('${priceFormat(item.soni * item.snarhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.soni * item.snarhi)} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    final Directory output = await getApplicationDocumentsDirectory();
    final file = File("${output.path}/Ma\'lumotlar.pdf");
    await file.writeAsBytes(await pdf.save());
    final filePath = "${output.path}/Ma\'lumotlar.pdf";
    OpenFile.open(filePath);
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => PdfViewerScreen(path: filePath, data: data),
    //   ),
    // );
  }
  Future<void> createPdfIncome(IncomeResult data) async {
    final ttf = await loadFont('assets/fonts/OpenSans.ttf');
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.standard,
        build: (context) {
          return [
            pw.Text(
              '№: ${data.ndoc}',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, font: ttf),
            ),
            pw.Text(
              'Sana: ${DateFormat('yyyy-MM-dd').format(data.sana)}',
              style: pw.TextStyle(fontSize: 12, font: ttf),
            ),
            pw.Text(
              'Xaridor: ${data.staff}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Sana: ${data.vaqt}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.Text(
              'Agent: ${CacheService.getName()}',
              style: pw.TextStyle(font: ttf),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(0.5), // T/r
                1: const pw.FlexColumnWidth(5), // Nomi
                2: const pw.FlexColumnWidth(1), // s/n
                3: const pw.FlexColumnWidth(2), // Narxi
                4: const pw.FlexColumnWidth(2), // Summa
              },
              children: [
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('№', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf,),textAlign: pw.TextAlign.center),
                    pw.Text('Nomi', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text('Soni', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text('Narxi', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                    pw.Text('Summa', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
                // Data rows
                // ...data.sklPrTov.map((item) {
                //   return pw.TableRow(
                //     verticalAlignment: pw.TableCellVerticalAlignment.middle,
                //     children: [
                //       // pw.Text((data.sklPrTov.indexOf(item) + 1).toString(), style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                //       pw.Text("  ${item.name}", style: pw.TextStyle(font: ttf),),
                //       pw.Text(item.soni.toString(), style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                //       item.narhi ==0?pw.Text('${priceFormat(item.narhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.narhi.toInt())} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                //       item.narhi ==0?pw.Text('${priceFormat(item.soni * item.narhiS)} \$', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center):pw.Text('${priceFormat(item.soni * item.narhi.toInt())} so\'m', style: pw.TextStyle(font: ttf),textAlign: pw.TextAlign.center),
                //     ],
                //   );
                // }).toList(),
              ],
            ),
            pw.Table(
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(5.1),
                2: const pw.FlexColumnWidth(5),
              },
              children: [
                pw.TableRow(
                  verticalAlignment: pw.TableCellVerticalAlignment.middle,
                  children: [
                    pw.Text('Jami summa:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold,fontBold: pw.Font.timesBold(), font: ttf,),textAlign: pw.TextAlign.center),
                    pw.Text("${priceFormat(data.sm.toInt())} so'm", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontBold: pw.Font.timesBold(),font: ttf),textAlign: pw.TextAlign.center,),
                    pw.Text("${priceFormat(data.smS)} \$", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontBold: pw.Font.timesBold(),font: ttf),textAlign: pw.TextAlign.center),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 8),
          ];
        },
      ),
    );

    final Directory output = await getApplicationDocumentsDirectory();
    final file = File("${output.path}/Ma\'lumotlar.pdf");
    await file.writeAsBytes(await pdf.save());
    final filePath = "${output.path}/Ma\'lumotlar.pdf";
    OpenFile.open(filePath);
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => PdfViewerScreen(path: filePath, data: data),
    //   ),
    // );
  }

}