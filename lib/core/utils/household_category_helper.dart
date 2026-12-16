/// Returns true when [categoryName] belongs to household / domestic staff
/// categories (Maid, Cook, Driver, Guard, Gardener, Helper, etc.) that use
/// [HouseholdWorkScreen] instead of the skilled-worker browse list.
bool isHouseholdCategory(String categoryName) {
  final lower = categoryName.toLowerCase().trim();
  const keywords = [
    'maid',
    'cook',
    'chef',
    'driver',
    'guard',
    'security',
    'gardener',
    'mali',
    'helper',
    'nanny',
    'aya',
    'cleaner',
    'housekeeping',
  ];
  return keywords.any((k) => lower.contains(k));
}
