import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdf_document/pdf_document.dart' as doc;
import 'package:pdf_graphics/pdf_graphics.dart' as graphics;
import 'package:xml/xml.dart';

import 'plan.dart';

List<String> dishLines(Dish d) => [
  d.label,
  '${d.count} porciones · ${d.recipe.prepMinutes} min',
  'Ingredientes',
  ...d.ingredients.map(ingredient),
  'Preparación',
  for (final t in tasks(d)) '${t.index + 1}. ${t.text}',
  if (d.recipe.notes.isNotEmpty) 'Notas: ${d.recipe.notes}',
];

Future<Uint8List> makePdf(String title, List<String> lines) async {
  final pdf = pw.Document();
  final body = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Inter-Regular.ttf'),
  );
  final heading = pw.Font.ttf(
    await rootBundle.load('assets/fonts/PlayfairDisplay-Regular.ttf'),
  );
  pdf.addPage(
    pw.MultiPage(
      maxPages: 120,
      theme: pw.ThemeData.withFont(base: body),
      header: (_) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 16),
        child: pw.Text(
          'NutriFlow',
          style: pw.TextStyle(font: heading, fontSize: 18),
        ),
      ),
      footer: (ctx) => pw.Text('${ctx.pageNumber} / ${ctx.pagesCount}'),
      build: (_) => [
        pw.Text(title, style: pw.TextStyle(font: heading, fontSize: 24)),
        pw.SizedBox(height: 14),
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Text(line),
          ),
      ],
    ),
  );
  return pdf.save();
}

Future<void> exportPdf(
  BuildContext context,
  String title,
  List<String> lines,
) async {
  try {
    await Printing.sharePdf(
      bytes: await makePdf(title, lines),
      filename: 'NutriFlow.pdf',
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo exportar este PDF.')),
      );
    }
  }
}

/// Minimal editable OOXML document, with all text preserved in paragraphs.
Uint8List makeWord(String title, List<String> lines) {
  final xml = XmlNodeBuilder();
  xml.processing('xml', 'version="1.0" encoding="UTF-8"');
  xml.element(
    'w:document',
    namespaceUris: {
      'w': 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
    },
    nest: () {
      xml.element(
        'w:body',
        nest: () {
          for (final line in [title, ...lines]) {
            xml.element(
              'w:p',
              nest: () {
                xml.element(
                  'w:r',
                  nest: () {
                    xml.element(
                      'w:t',
                      attributes: {'xml:space': 'preserve'},
                      nest: line,
                    );
                  },
                );
              },
            );
          }
        },
      );
    },
  );
  final files = Archive();
  void add(String name, String content) {
    final bytes = utf8.encode(content);
    files.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  add(
    '[Content_Types].xml',
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>',
  );
  add(
    '_rels/.rels',
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>',
  );
  add('word/document.xml', xml.buildDocument().toXmlString());
  return Uint8List.fromList(ZipEncoder().encode(files));
}

bool get canExportWord =>
    kIsWeb ||
    [
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.linux,
    ].contains(defaultTargetPlatform);

Future<void> exportWord(
  BuildContext context,
  String title,
  List<String> lines,
) async {
  try {
    final file = XFile.fromData(
      makeWord(title, lines),
      name: 'NutriFlow.docx',
      mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    );
    if (kIsWeb) {
      await file.saveTo('NutriFlow.docx');
    } else {
      final location = await getSaveLocation(
        suggestedName: 'NutriFlow.docx',
        acceptedTypeGroups: const [
          XTypeGroup(label: 'Documento Word', extensions: ['docx']),
        ],
      );
      if (location != null) {
        await file.saveTo(location.path);
      }
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo exportar este documento Word.'),
        ),
      );
    }
  }
}

Future<String> fileText(XFile file) async {
  if (await file.length() > 6000000) throw const FormatException();
  final bytes = await file.readAsBytes();
  final ext = file.name.toLowerCase().split('.').last;
  if (ext == 'txt') return utf8.decode(bytes);
  if (ext == 'docx') {
    final data = ZipDecoder().decodeBytes(bytes).findFile('word/document.xml');
    if (data == null || data.size > 3000000) throw const FormatException();
    final xml = XmlDocument.parse(utf8.decode(data.content));
    return xml
        .findAllElements(
          'p',
          namespaceUri:
              'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
        )
        .map(
          (p) => p
              .findAllElements(
                't',
                namespaceUri: 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
              )
              .map((e) => e.innerText)
              .join(),
        )
        .join('\n');
  }
  if (ext != 'pdf') throw const FormatException();
  final pdf = doc.PdfDocument.open(bytes);
  if (pdf.pageCount > 25) throw const FormatException();
  return [
    for (var i = 0; i < pdf.pageCount; i++)
      graphics.PdfTextExtractor.extract(pdf, i).text,
  ].join('\n');
}

class Draft {
  Draft(String input) {
    int section = 0;
    for (var line in const LineSplitter().convert(input)) {
      line = line.trim().replaceFirst(RegExp(r'^[-•]\s*'), '');
      if (line.isEmpty ||
          line == 'NutriFlow' ||
          RegExp(r'^\d+\s*/\s*\d+$').hasMatch(line)) {
        continue;
      }
      if (RegExp(r'^notas?\s*:', caseSensitive: false).hasMatch(line)) {
        section = 3;
        extra.add(
          line.replaceFirst(
            RegExp(r'^notas?\s*:\s*', caseSensitive: false),
            '',
          ),
        );
        continue;
      }
      if (RegExp(
        r'^ingredientes?\s*:?$',
        caseSensitive: false,
      ).hasMatch(line)) {
        section = 1;
        continue;
      }
      if (RegExp(
        r'^(preparaci[oó]n|elaboraci[oó]n|pasos?|instrucciones)\s*:?$',
        caseSensitive: false,
      ).hasMatch(line)) {
        section = 2;
        continue;
      }
      if (section == 1) {
        final m = RegExp(
          r'^(\d+(?:[.,]\d+)?)\s*(kg|ml|g|l|u|hojas|cda|cdta)\b\s*(?:de\s+|·\s*)?(.+)$',
          caseSensitive: false,
        ).firstMatch(line);
        ingredients.add(
          m == null ? (line, '', 'g') : (m[3]!, m[1]!, m[2]!.toLowerCase()),
        );
      } else if (section == 2) {
        steps.add(line.replaceFirst(RegExp(r'^\d+[.)]\s+'), ''));
      } else if (title.isEmpty) {
        title = line;
      } else {
        extra.add(line);
      }
    }
  }
  String title = '';
  final ingredients = <(String, String, String)>[];
  final steps = <String>[], extra = <String>[];
}

Future<Draft?> importRecipe(BuildContext context) async {
  final text = TextEditingController();
  String error = '';
  return showDialog<Draft>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => AlertDialog(
        title: const Text('Importar receta'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Una receta por vez. Revisá el texto antes de continuar. Usá los títulos Ingredientes y Preparación.',
              ),
              TextButton.icon(
                icon: const Icon(Icons.attach_file),
                label: const Text('Word (.docx), PDF o TXT'),
                onPressed: () async {
                  try {
                    final file = await openFile(
                      acceptedTypeGroups: [
                        const XTypeGroup(
                          label: 'Recetas',
                          extensions: ['pdf', 'docx', 'txt'],
                          mimeTypes: [
                            'application/pdf',
                            'text/plain',
                            'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
                          ],
                        ),
                      ],
                    );
                    if (file == null) return;
                    final raw = await fileText(file);
                    if (raw.trim().isEmpty || raw.length > 30000) {
                      throw const FormatException();
                    }
                    if (ctx.mounted) {
                      refresh(() {
                        text.text = raw;
                        error = '';
                      });
                    }
                  } catch (_) {
                    if (ctx.mounted) {
                      refresh(
                        () => error = 'Pegá el texto o elegí un documento con texto seleccionable de hasta 6 MB y 25 páginas.',
                      );
                    }
                  }
                },
              ),
              TextField(
                controller: text,
                minLines: 5,
                maxLines: 10,
                maxLength: 30000,
                decoration: const InputDecoration(
                  hintText: 'Nombre\nIngredientes\n150 g de arroz\nPreparación\n1. Lavá el arroz.',
                ),
              ),
              if (error.isNotEmpty) Text(error),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () {
              if (text.text.trim().isNotEmpty) {
                Navigator.pop(ctx, Draft(text.text));
              }
            },
            child: const Text('Revisar receta'),
          ),
        ],
      ),
    ),
  );
}
