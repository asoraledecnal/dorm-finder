class ChecklistItem {
  const ChecklistItem(this.number, this.label);

  /// Saved in the database. Never change the number of an existing item.
  final int number;
  final String label;
}

const safetyItems = [
  ChecklistItem(1, 'Clear fire exit'),
  ChecklistItem(2, 'Fire extinguisher or smoke alarm'),
  ChecklistItem(3, 'Working door locks'),
  ChecklistItem(4, 'Guard or CCTV'),
  ChecklistItem(5, 'Well-lit street'),
];

const houseRuleItems = [
  ChecklistItem(6, 'Has a curfew'),
  ChecklistItem(7, 'Visitors allowed'),
  ChecklistItem(8, 'Cooking allowed'),
  ChecklistItem(9, 'Laundry allowed'),
  ChecklistItem(10, 'Minimum stay required'),
];

const checklistLength = 10;
