import 'package:flutter_test/flutter_test.dart';
import 'package:cura/util.dart';

void main() {
  test('example from the spec: P1,000 at 20%', () {
    expect(Donation.charityShare(1000, 20), 200);
    expect(Donation.sellerShare(1000, 20), 800);
  });

  test('charity + seller always equals price for every allowed percentage', () {
    for (var pct = Donation.minPct; pct <= Donation.maxPct; pct += Donation.step) {
      for (final price in [1.0, 99.99, 350.0, 1234.56, 4500.0]) {
        final total = Donation.charityShare(price, pct) +
            Donation.sellerShare(price, pct);
        expect((total - price).abs() < 0.005, true,
            reason: 'price $price at $pct%');
      }
    }
  });

  test('100% sends everything to charity', () {
    expect(Donation.sellerShare(500, 100), 0);
    expect(Donation.charityShare(500, 100), 500);
  });

  test('peso formatting', () {
    expect(peso(1000), '₱1,000');
    expect(peso(1234.5), '₱1,234.50');
    expect(peso(0), '₱0');
  });
}
