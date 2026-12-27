import '../search/directory.dart';

enum ApplicationStatus {
  toAsk('To ask'),
  applied('Applied'),
  accepted('Accepted'),
  rejected('Rejected');

  const ApplicationStatus(this.label);

  final String label;
}

/// A company that the user keeps track of. The details are a copy, because the
/// list can change in a later version.
class SavedCompany {
  const SavedCompany({
    required this.id,
    required this.name,
    required this.status,
    this.listingId,
    this.field,
    this.address = '',
    this.phone = '',
    this.link = '',
    this.point,
    this.notes = '',
  });

  final int id;
  final String name;
  final ApplicationStatus status;

  /// The search list entry this came from. Null if typed in by hand.
  final String? listingId;
  final CompanyField? field;
  final String address;
  final String phone;
  final String link;

  /// Null if typed in by hand.
  final GeoPoint? point;
  final String notes;
}
