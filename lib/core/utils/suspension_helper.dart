/// Shared helper to detect permanent suspension / ban across user & worker models.
bool isAccountSuspended({String? userStatus, String? workerStatus}) {
  bool check(String? s) {
    final lower = (s ?? '').trim().toLowerCase();
    return lower == 'suspended' ||
        lower == 'permanently_suspended' ||
        lower == 'permanent_suspend' ||
        lower == 'banned' ||
        lower == 'blocked';
  }

  return check(userStatus) || check(workerStatus);
}
