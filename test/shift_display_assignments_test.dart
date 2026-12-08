import 'package:facility_management_app/src/domain/entities/shift_entity.dart';
import 'package:flutter_test/flutter_test.dart';

ShiftAssignmentEntity _assignment(
  int id, {
  String? unassignedAt,
  String? reason,
}) => ShiftAssignmentEntity(
  id: id,
  attendant: ShiftAttendantEntity(id: id, fullName: 'Person $id'),
  isSlotLead: false,
  unassignedAt: unassignedAt,
  unassignedReason: reason,
);

void main() {
  test('displayAssignments lists removed rows after active ones', () {
    final shift = ShiftEntity(
      id: 1,
      shiftTemplateId: 1,
      facility: const ShiftFacilityEntity(id: 1, name: 'F', address: ''),
      shiftTemplateName: 'T',
      shiftDate: '2026-12-07',
      startTime: '14:30:00',
      endTime: '22:00:00',
      status: '',
      assignments: [
        _assignment(
          1265,
          unassignedAt: '2026-12-07T06:27:18+00:00',
          reason: 'leave_approved',
        ),
        _assignment(1266),
      ],
    );

    expect(shift.displayAssignments.map((a) => a.id), [1266, 1265]);
    expect(shift.displayAssignments.last.isActive, isFalse);
    // WHY: removed attendants must not count as assigned.
    expect(shift.assignedAttendants.map((a) => a.id), [1266]);
  });
}
