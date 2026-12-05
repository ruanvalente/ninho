/// Where the child profile setup flow was entered from.
///
/// The sensory preferences screen ends the flow: a new user completing
/// onboarding continues to the child home, while a guardian who opened the
/// setup from the guardian Home returns to it instead.
enum ChildProfileSetupOrigin { onboarding, guardianHome }
