import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:leaseseal/data/jurisdictions.dart';
import 'package:leaseseal/main.dart';
import 'package:leaseseal/models/lease_models.dart';
import 'package:leaseseal/services/api_service.dart';
import 'package:leaseseal/services/billing_service.dart';
import 'package:leaseseal/services/pdf_report_service.dart';
import 'package:leaseseal/state/vault_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Jurisdiction rules resolve accurately for AU, CA AB 2801, and UK', () {
    final nsw = jurisdictionByCode('AU-NSW');
    expect(nsw.returnDeadlineDays, 14);
    expect(nsw.tribunalName, 'NCAT');

    final ca = jurisdictionByCode('US-CA');
    expect(ca.returnDeadlineDays, 21);
    expect(ca.statute, contains('AB 2801'));

    final uk = jurisdictionByCode('UK-EW');
    expect(uk.returnDeadlineDays, 10);
    expect(uk.currencyCode, 'GBP');
  });

  test('Demo property calculates deterministic SHA-256 manifest and protection score', () {
    final prop = buildDemoSampleProperty();
    final hash1 = prop.computeLocalManifestHash();
    final hash2 = prop.computeLocalManifestHash();
    expect(hash1.length, 64);
    expect(hash1, equals(hash2));
    expect(prop.protectionScore, greaterThan(50));
    expect(prop.rooms.length, greaterThanOrEqualTo(4));
  });

  test('PDF Condition Report generator produces valid PDF binary', () async {
    final prop = buildDemoSampleProperty();
    final pdfBytes = await PdfReportService.buildConditionReportPdf(
      property: prop,
      certificate: null,
      isPro: true,
    );
    expect(pdfBytes.length, greaterThan(1500));
    expect(String.fromCharCodes(pdfBytes.take(5)), equals('%PDF-'));
  });

  testWidgets('Onboarding transitions into Vault dashboard and switches tabs cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final controller = VaultController(
      api: LeaseSealApiService(),
      billing: BillingService(),
    );
    await controller.initialize();

    await tester.pumpWidget(LeaseSealApp(controllerOverride: controller));
    await tester.pumpAndSettle();

    expect(find.text('Protect your bond from Day 1.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Open My Deposit Vault'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open My Deposit Vault'));
    await tester.pumpAndSettle();

    expect(find.text('Room Walkthrough'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kitchen'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Kitchen'), findsOneWidget);

    // Switch to Seal & PDF tab
    await tester.tap(find.text('Seal & PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Move-In vs Move-Out Matrix'), findsOneWidget);

    // Switch to Letters tab
    await tester.tap(find.text('Letters'));
    await tester.pumpAndSettle();
    expect(find.text('Generate Jurisdiction Letter'), findsOneWidget);

    // Switch to Account tab
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('CONNECTED CLOUD INFRASTRUCTURE'), findsOneWidget);
  });
}
