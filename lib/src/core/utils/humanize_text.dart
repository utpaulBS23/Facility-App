/// Turns a machine key into display words: `leaveApproved`, `leave_approved`
/// and `leave-approved` all become `Leave Approved`.
///
/// WHY: the backend sends free-form reason strings (e.g. `unassigned_reason`)
/// that the app has no translation for, so the raw key is made readable
/// instead of being shown as-is or hidden. English only.
String humanizeKey(String raw) {
  final spaced = raw
      // `leaveApproved` -> `leave Approved`
      .replaceAllMapped(RegExp(r'(?<=[a-z0-9])(?=[A-Z])'), (_) => ' ')
      // `HRApproved` -> `HR Approved`
      .replaceAllMapped(RegExp(r'(?<=[A-Z])(?=[A-Z][a-z])'), (_) => ' ')
      .replaceAll(RegExp(r'[_\-\s]+'), ' ')
      .trim();

  if (spaced.isEmpty) return '';

  return spaced
      .split(' ')
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}
