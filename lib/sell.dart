import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  String? _category;
  String? _condition;
  String? _charityId;
  double _pct = Donation.minPct.toDouble();
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    super.dispose();
  }

  double get _priceValue =>
      double.tryParse(_price.text.trim().replaceAll(',', '')) ?? 0;

  Future<void> _pickImage() async {
    try {
      final x = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 1200);
      if (x == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest =
          '${dir.path}/cura_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(x.path).copy(dest);
      if (mounted) setState(() => _imagePath = dest);
    } catch (_) {
      if (mounted) snack(context, 'Could not load that photo. Try another.');
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    store.addProduct(
      name: _name.text,
      description: _desc.text,
      category: _category!,
      condition: _condition!,
      price: _priceValue,
      charityId: _charityId!,
      pct: _pct.round(),
      imagePath: _imagePath,
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Cura.teal, size: 40),
        title: const Text('Listing submitted'),
        content: const Text(
            'Your item is now Pending. It will appear in the marketplace once an admin approves it.'),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    final pct = _pct.round();
    final price = _priceValue;
    return Scaffold(
      appBar: AppBar(
        title: Text('Sell an Item', style: serif(size: 22)),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CustomPaint(
                painter: _DashedBorder(color: const Color(0x802F6B4C)),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: _imagePath != null && !kIsWeb
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(File(_imagePath!),
                              fit: BoxFit.cover, width: double.infinity),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.photo_camera_outlined,
                                size: 38, color: Cura.tealDark),
                            const SizedBox(height: 8),
                            const Text('Tap to upload photos',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                                kIsWeb
                                    ? 'Photo upload works on the phone app'
                                    : '(or choose from gallery)',
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                ),
              ),
            ),
            _label('Product Name *'),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              maxLength: 60,
              decoration: const InputDecoration(
                  hintText: 'e.g. Denim Jacket', counterText: ''),
              validator: (v) =>
                  sanitize(v ?? '').length < 3 ? 'Enter a product name' : null,
            ),
            _label('Description *'),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                  hintText: 'Size, condition, anything buyers should know',
                  counterText: ''),
              validator: (v) => sanitize(v ?? '').length < 10
                  ? 'Describe the item (at least 10 characters)'
                  : null,
            ),
            _label('Category *'),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              hint: const Text('Select category'),
              items: [
                for (final c in categories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'Choose a category' : null,
            ),
            _label('Condition *'),
            DropdownButtonFormField<String>(
              initialValue: _condition,
              isExpanded: true,
              hint: const Text('Select condition'),
              items: [
                for (final c in conditions)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _condition = v),
              validator: (v) => v == null ? 'Choose a condition' : null,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Price (₱) *'),
                      TextFormField(
                        controller: _price,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        decoration:
                            const InputDecoration(hintText: 'e.g. 1000'),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final n = double.tryParse(
                              (v ?? '').trim().replaceAll(',', ''));
                          if (n == null || n <= 0) return 'Enter a price';
                          if (n > 1000000) return 'Too high';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Charity *'),
                      DropdownButtonFormField<String>(
                        initialValue: _charityId,
                        isExpanded: true,
                        hint: const Row(
                          children: [
                            Icon(Icons.favorite, size: 16, color: Cura.tealDark),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text('Choose a charity',
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                        items: [
                          for (final c in store.charities)
                            DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name,
                                  overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (v) => setState(() => _charityId = v),
                        validator: (v) => v == null ? 'Choose one' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            _label('Donation Percentage: $pct%'),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 5,
                activeTrackColor: Cura.teal,
                inactiveTrackColor: const Color(0x33000000),
                thumbColor: Colors.white,
                overlayColor: const Color(0x222F6B4C),
              ),
              child: Slider(
                value: _pct,
                min: Donation.minPct.toDouble(),
                max: Donation.maxPct.toDouble(),
                divisions:
                    (Donation.maxPct - Donation.minPct) ~/ Donation.step,
                label: '$pct%',
                onChanged: (v) => setState(() => _pct = v),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0x66DCE5A3),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _CalcCell(
                      icon: Icons.favorite,
                      amount: peso(Donation.charityShare(price, pct)),
                      label: 'To Charity',
                    ),
                  ),
                  Container(width: 1, height: 44, color: const Color(0x332F6B4C)),
                  Expanded(
                    child: _CalcCell(
                      icon: Icons.storefront,
                      amount: peso(Donation.sellerShare(price, pct)),
                      label: 'To Seller',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Cura.tealDark),
              onPressed: _saving ? null : _submit,
              child: const Text('Submit Listing'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalcCell extends StatelessWidget {
  final IconData icon;
  final String amount, label;
  const _CalcCell(
      {required this.icon, required this.amount, required this.label});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: Cura.teal),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(amount,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
}

class _DashedBorder extends CustomPainter {
  final Color color;
  _DashedBorder({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(16));
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder old) => old.color != color;
}
