import 'dart:convert';
import 'dart:typed_data';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/data/local_bill_pdf_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/challans/data/local_challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/managed_assets/data/drift_managed_asset_repository.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_asset.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/image_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_data.dart';

void main() {
  test(
    'Challan and Bill retain immutable database-backed company logo snapshots',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final assets = DriftManagedAssetRepository(database);
      final profiles = DriftBusinessProfileRepository(database);
      final logoOne = await assets.importImageBytes(
        bytes: transparentPngBytes(width: 12, height: 6),
        originalFilename: 'jay-tex.png',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final operatorPhoto = await assets.importImageBytes(
        bytes: jpegBytes(width: 8, height: 8),
        originalFilename: 'operator.jpg',
        type: ManagedAssetType.userProfilePhoto,
      );
      final profileOne = await profiles.completeInitialSetup(
        validBusinessProfile(logoAssetId: logoOne.id),
      );
      final party = await DriftPartyRepository(database).add(validParty());
      final quality = (await DriftQualityRepository(database).list()).single;
      final challans = DriftChallanRepository(database);
      final saved = await challans.create(
        testChallanDraft(
          company: CompanySnapshot.fromProfile(profileOne),
          partyId: party.id,
          qualityId: quality.id,
          takaCount: 13,
        ),
        saveToken: 'company-logo-snapshot-1',
      );
      final documentLogo = await assets.getById(saved.company.logoAssetId!);

      expect(documentLogo!.type, ManagedAssetType.documentCompanyLogoSnapshot);
      expect(documentLogo.bytes, logoOne.bytes);

      final logoTwo = await assets.importImageBytes(
        bytes: jpegBytes(width: 14, height: 7),
        originalFilename: 'new-logo.jpg',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final profileTwo = await profiles.createNewVersion(
        validBusinessProfile(logoAssetId: logoTwo.id),
      );
      final stillOld = await challans.getById(saved.id);
      expect(stillOld!.company.logoAssetId, documentLogo.id);

      final bills = DriftBillRepository(database);
      final billDraft = await bills.getOrCreateDraft(stillOld);
      expect(billDraft.company.logoAssetId, documentLogo.id);
      final finalised = await bills.finalise(
        billDraft.id,
        BillDraft(
          billDate: DateTime.utc(2026, 8, 1),
          supplyDate: DateTime.utc(2026, 8, 1),
          dueDays: 30,
          rate: ExactRate.parse('26.50'),
          placeOfSupplyState: 'Gujarat',
          placeOfSupplyStateCode: '24',
          remark: 'Snapshot verification',
        ),
      );

      final loadedIds = <String?>[];
      Future<Uint8List?> loader(String? id) async {
        loadedIds.add(id);
        return assets.getBytes(id);
      }

      final challanPdf = LocalChallanPdfService(assetLoader: loader);
      final billPdf = LocalBillPdfService(assetLoader: loader);
      final before = await challanPdf.buildPdf(stillOld);
      final billBytes = await billPdf.buildPdf(finalised);
      await profiles.createNewVersion(validBusinessProfile());
      final after = await challanPdf.buildPdf(
        (await challans.getById(saved.id))!,
      );

      expect(_pageCount(before), _pageCount(after));
      expect(loadedIds.where((id) => id == documentLogo.id), hasLength(3));
      expect(loadedIds, isNot(contains(logoTwo.id)));
      expect(loadedIds, isNot(contains(operatorPhoto.id)));
      expect(await assets.getById(documentLogo.id), isNotNull);
      expect(_pageCount(before), 1);
      expect(_pageCount(billBytes), 1);

      final next = await challans.create(
        testChallanDraft(
          company: CompanySnapshot.fromProfile(profileTwo),
          partyId: party.id,
          qualityId: quality.id,
          takaCount: 1,
        ),
        saveToken: 'company-logo-snapshot-2',
      );
      expect(next.company.logoAssetId, isNot(documentLogo.id));
    },
  );

  test('adaptive Challan layouts remain one A4 page with a logo', () async {
    final logo = transparentPngBytes(width: 24, height: 10);
    final service = LocalChallanPdfService(
      assetLoader: (id) async => id == 'document-logo' ? logo : null,
    );
    for (final count in [1, 12, 13, 24, 25, 36, 37, 48]) {
      final bytes = await service.buildPdf(
        testChallan(takaCount: count, logoAssetId: 'document-logo'),
      );
      expect(_pageCount(bytes), 1, reason: '$count taka with logo');
    }
  });
}

int _pageCount(List<int> bytes) => RegExp(
  r'/Type\s*/Page\b',
).allMatches(latin1.decode(bytes, allowInvalid: true)).length;
