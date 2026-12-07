import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Verification status matching `Sure App Final.html` (`kyc`: none | pending |
/// verified | rejected).
enum KycStatus { none, pending, verified, rejected }

enum KycDocType { nrc, passport, dl }

extension KycDocTypeX on KycDocType {
  String get label => switch (this) {
    KycDocType.nrc => 'NRC',
    KycDocType.passport => 'Passport',
    KycDocType.dl => 'Driving licence',
  };

  String get numberLabel => switch (this) {
    KycDocType.nrc => 'NRC number',
    KycDocType.passport => 'Passport number',
    KycDocType.dl => 'Licence number',
  };

  String get numberPlaceholder => switch (this) {
    KycDocType.nrc => 'e.g. 12/KaMaYa(N)123456',
    KycDocType.passport => 'e.g. MA1234567',
    KycDocType.dl => 'e.g. YGN/123456',
  };
}

@immutable
class KycFormData {
  const KycFormData({
    this.fullName = '',
    this.phone = '',
    this.dob = '',
    this.gender = '',
    this.address = '',
    this.docType = KycDocType.nrc,
    this.docNumber = '',
    this.frontUploaded = false,
    this.backUploaded = false,
    this.selfieUploaded = false,
    this.consentAccurate = false,
    this.consentTerms = false,
  });

  final String fullName;
  final String phone;
  final String dob;
  final String gender;
  final String address;
  final KycDocType docType;
  final String docNumber;
  final bool frontUploaded;
  final bool backUploaded;
  final bool selfieUploaded;
  final bool consentAccurate;
  final bool consentTerms;

  bool get isFormReady =>
      fullName.trim().isNotEmpty &&
      dob.trim().isNotEmpty &&
      docNumber.trim().isNotEmpty &&
      frontUploaded &&
      backUploaded &&
      selfieUploaded;

  bool get isConsentReady => consentAccurate && consentTerms;

  KycFormData copyWith({
    String? fullName,
    String? phone,
    String? dob,
    String? gender,
    String? address,
    KycDocType? docType,
    String? docNumber,
    bool? frontUploaded,
    bool? backUploaded,
    bool? selfieUploaded,
    bool? consentAccurate,
    bool? consentTerms,
  }) => KycFormData(
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    dob: dob ?? this.dob,
    gender: gender ?? this.gender,
    address: address ?? this.address,
    docType: docType ?? this.docType,
    docNumber: docNumber ?? this.docNumber,
    frontUploaded: frontUploaded ?? this.frontUploaded,
    backUploaded: backUploaded ?? this.backUploaded,
    selfieUploaded: selfieUploaded ?? this.selfieUploaded,
    consentAccurate: consentAccurate ?? this.consentAccurate,
    consentTerms: consentTerms ?? this.consentTerms,
  );
}

@immutable
class KycState {
  const KycState({
    this.status = KycStatus.none,
    this.form = const KycFormData(),
  });

  final KycStatus status;
  final KycFormData form;

  KycState copyWith({KycStatus? status, KycFormData? form}) => KycState(
    status: status ?? this.status,
    form: form ?? this.form,
  );
}

/// Local UI state for Account Verification (KYC) ready for API integration.
class KycController extends Notifier<KycState> {
  @override
  KycState build() => const KycState();

  void prefill({String? name, String? phone}) {
    final f = state.form;
    if (f.fullName.isNotEmpty || f.phone.isNotEmpty) return;
    state = state.copyWith(
      form: f.copyWith(
        fullName: name ?? f.fullName,
        phone: phone ?? f.phone,
      ),
    );
  }

  void updateForm(KycFormData Function(KycFormData) fn) {
    state = state.copyWith(form: fn(state.form));
  }

  void submit() {
    state = state.copyWith(status: KycStatus.pending);
  }

  void setStatus(KycStatus status) {
    state = state.copyWith(status: status);
  }

  void resetUploadsForRetry() {
    state = state.copyWith(
      form: state.form.copyWith(
        frontUploaded: false,
        backUploaded: false,
        selfieUploaded: false,
        consentAccurate: false,
        consentTerms: false,
      ),
    );
  }
}

final kycProvider = NotifierProvider<KycController, KycState>(
  KycController.new,
);
