/// Usage type offered in the MVP profile selection.
enum UsageProfile {
  child,
  guardian,
  professional;

  bool get isAvailableInMvp => this != UsageProfile.professional;
}
