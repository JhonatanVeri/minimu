// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonRetry => 'Retry';

  @override
  String get prefsOpen => 'Language and theme';

  @override
  String get prefsLanguage => 'Language';

  @override
  String get prefsTheme => 'Theme';

  @override
  String get prefsLight => 'Light';

  @override
  String get prefsDark => 'Dark';

  @override
  String get prefsSystem => 'System';

  @override
  String get prefsSaveError =>
      'Your preference could not be saved. It was applied on this device only.';

  @override
  String get authLogoAlt => 'MINIMU';

  @override
  String get authImageAlt => 'MINIMU illustration';

  @override
  String get authTagline => 'Institutional academic platform';

  @override
  String get authBackToLogin => 'Back to sign in';

  @override
  String get authFieldsEmail => 'Email address';

  @override
  String get authFieldsEmailPlaceholder => 'you@school.edu';

  @override
  String get authFieldsPassword => 'Password';

  @override
  String get authFieldsPasswordPlaceholder => 'Your password';

  @override
  String get authFieldsShowPassword => 'Show password';

  @override
  String get authFieldsHidePassword => 'Hide password';

  @override
  String get authLoginCaption =>
      'Your school\'s entire academic management, in one place.';

  @override
  String get authLoginHeading => 'Welcome back';

  @override
  String get authLoginSubheading => 'Sign in with your institutional account';

  @override
  String get authLoginSubmit => 'Sign in';

  @override
  String get authLoginSubmitting => 'Signing in…';

  @override
  String get authLoginForgot => 'Forgot your password?';

  @override
  String get authLoginNewSchool => 'Is your school not on MINIMU yet?';

  @override
  String get authLoginRegister => 'Request access';

  @override
  String get authLoginFeatureMulti => 'Multi-institution';

  @override
  String get authLoginFeatureAcademic => 'Academic management';

  @override
  String get authLoginFeatureSecure => 'Secure access';

  @override
  String get authOtpHeading => 'Two-step verification';

  @override
  String get authOtpHint => 'We sent a 6-digit code to';

  @override
  String get authOtpYourEmail => 'your email';

  @override
  String authOtpBoxLabel(int n, int total) {
    return 'Digit $n of $total';
  }

  @override
  String get authOtpVerify => 'Verify';

  @override
  String get authOtpVerifying => 'Verifying…';

  @override
  String get authOtpRemaining => 'Time remaining';

  @override
  String get authOtpExpiring => 'Code about to expire!';

  @override
  String get authOtpExpired => 'The code has expired. Request a new one.';

  @override
  String get authOtpResend => 'Resend code';

  @override
  String authOtpResendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get authOtpResending => 'Sending…';

  @override
  String get authOtpResent => 'We sent you a new code.';

  @override
  String get authOtpPaste => 'You can paste the whole code.';

  @override
  String get authResetCaption => 'Get back into your account securely.';

  @override
  String get authResetRequestHeading => 'Reset password';

  @override
  String get authResetRequestIntro =>
      'Enter your email and we\'ll send you a link to create a new password.';

  @override
  String get authResetSend => 'Send link';

  @override
  String get authResetSending => 'Sending…';

  @override
  String get authResetSentHeading => 'Check your inbox';

  @override
  String get authResetSentBody =>
      'If the email is registered, you\'ll receive a link to reset your password. Check your spam folder too.';

  @override
  String get authResetNewHeading => 'Create your new password';

  @override
  String get authResetNewIntro =>
      'Choose a strong password that you don\'t use anywhere else.';

  @override
  String get authResetNewPassword => 'New password';

  @override
  String get authResetConfirmPassword => 'Confirm password';

  @override
  String get authResetChange => 'Change password';

  @override
  String get authResetChanging => 'Saving…';

  @override
  String get authResetRuleMin => 'At least 8 characters';

  @override
  String get authResetRuleMix => 'Letters and numbers';

  @override
  String get authResetRuleMatch => 'Passwords match';

  @override
  String get authResetStrength => 'Strength';

  @override
  String get authResetStrength0 => 'Very weak';

  @override
  String get authResetStrength1 => 'Weak';

  @override
  String get authResetStrength2 => 'Fair';

  @override
  String get authResetStrength3 => 'Good';

  @override
  String get authResetStrength4 => 'Excellent';

  @override
  String get authResetSuccessHeading => 'All set!';

  @override
  String get authResetSuccessBody =>
      'Your password was updated successfully. We\'ll take you to sign in in a few seconds.';

  @override
  String get authResetGoLogin => 'Go to sign in';

  @override
  String get authErrorsGeneric =>
      'An unexpected error occurred. Please try again.';

  @override
  String get authErrorsNetwork =>
      'We couldn\'t reach the server. Check your connection and try again.';

  @override
  String get authErrorsInvalidCredentials => 'Incorrect email or password.';

  @override
  String authErrorsAttemptsLeft(int count) {
    return 'Incorrect email or password. You have $count attempts left before your account is locked.';
  }

  @override
  String get authErrorsAttemptsLeftOne =>
      'Incorrect email or password. You have 1 attempt left before your account is locked.';

  @override
  String authErrorsLocked(int minutes) {
    return 'Your account is locked for $minutes minutes because of too many failed attempts.';
  }

  @override
  String authErrorsLockedUntil(String time) {
    return 'Your account is temporarily locked. You can try again in $time.';
  }

  @override
  String get authErrorsLockedTitle => 'Account temporarily locked';

  @override
  String get authErrorsInactive =>
      'Your account is inactive. Contact your institution\'s administrator.';

  @override
  String get authErrorsInvalidOtp => 'The code is incorrect or has expired.';

  @override
  String get authErrorsEmailRequired => 'Enter your email address.';

  @override
  String get authErrorsEmailInvalid =>
      'Enter a valid email, for example name@school.edu.';

  @override
  String get authErrorsPasswordRequired => 'Enter your password.';

  @override
  String get authErrorsPasswordMin =>
      'The password must be at least 8 characters long.';

  @override
  String get authErrorsPasswordsMismatch => 'The passwords don\'t match.';

  @override
  String get authErrorsResetSend =>
      'We couldn\'t send the email. Please try again later.';

  @override
  String get authErrorsResetInvalid =>
      'The link is invalid or has expired. Request a new one.';

  @override
  String get authErrorsResendFailed =>
      'We couldn\'t resend the code. Please try again.';
}
