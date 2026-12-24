class IssueIterationEntity {
  const IssueIterationEntity({
    required this.timestamp,
    required this.action,
    this.reason,
    this.photoUrl,
    this.photoPurpose,
    this.photoAlt,
    this.user,
  });

  final DateTime timestamp;
  final String action;
  final String? reason;
  final String? photoUrl;
  final String? photoPurpose;
  final String? photoAlt;
  final String? user;
}