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

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navStudents => 'Students';

  @override
  String get navTeachers => 'Teachers';

  @override
  String get navAcademic => 'Academic';

  @override
  String get navGrades => 'Grades';

  @override
  String get navChat => 'Chat';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navSettings => 'Settings';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navCourses => 'My courses';

  @override
  String get navActivities => 'Activities';

  @override
  String get navGradebook => 'Grading';

  @override
  String get navMyGrades => 'My grades';

  @override
  String get navInstitutions => 'Institutions';

  @override
  String get navRequests => 'Requests';

  @override
  String get navUsers => 'Users';

  @override
  String get navStaff => 'Staff';

  @override
  String get navHome => 'Home';

  @override
  String get navProfile => 'Profile';

  @override
  String get navForum => 'Forum';

  @override
  String get navSupport => 'Support';

  @override
  String get navMore => 'More';

  @override
  String get rolesSUPERADMIN => 'Super administrator';

  @override
  String get rolesRECTOR => 'Principal';

  @override
  String get rolesADMIN => 'Administrator';

  @override
  String get rolesDIRECTOR => 'Academic director';

  @override
  String get rolesTEACHER => 'Teacher';

  @override
  String get rolesSTUDENT => 'Student';

  @override
  String get rolesPARENT => 'Parent / Guardian';

  @override
  String get shellSkipToContent => 'Skip to content';

  @override
  String get shellMenuLabel => 'Main menu';

  @override
  String get shellOpenMenu => 'Open menu';

  @override
  String get shellCloseMenu => 'Close menu';

  @override
  String get shellCollapse => 'Collapse sidebar';

  @override
  String get shellExpand => 'Expand sidebar';

  @override
  String get shellBreadcrumbs => 'Breadcrumb';

  @override
  String get shellNotifications => 'Notifications';

  @override
  String get shellNotificationsEmpty => 'You have no notifications';

  @override
  String get shellNotificationsError => 'Notifications could not be loaded.';

  @override
  String shellNotificationsNew(int count) {
    return '$count new';
  }

  @override
  String get shellNotificationUSER_CREATED => 'Your account was created';

  @override
  String get shellNotificationCREDENTIALS_SENT =>
      'We sent you your credentials';

  @override
  String get shellNotificationGRADE_PUBLISHED => 'A grade was published';

  @override
  String get shellNotificationOther => 'New notification';

  @override
  String get shellUserMenu => 'User menu';

  @override
  String get shellLogout => 'Sign out';

  @override
  String get shellDefaultInstitution => 'My institution';

  @override
  String get shellParentNoChildren => 'No linked children';

  @override
  String get shellParentContact => 'Contact the principal';

  @override
  String get shellParentNoGrade => 'No grade';

  @override
  String get shellParentPick => 'Choose child';

  @override
  String get shellParentBlockedTitle => 'Access not available';

  @override
  String get shellParentBlockedBody =>
      'The parents module is not enabled for this institution. Contact the principal if you think this is a mistake.';

  @override
  String get shellLogoutConfirm => 'Are you sure you want to sign out?';

  @override
  String get shellMoreSections => 'More sections';

  @override
  String get dashboardLoadError => 'We couldn\'t load the data.';

  @override
  String get dashboardGoodMorning => 'Good morning,';

  @override
  String get dashboardGoodAfternoon => 'Good afternoon,';

  @override
  String get dashboardGoodEvening => 'Good evening,';

  @override
  String get dashboardViewAll => 'View all';

  @override
  String get dashboardView => 'View';

  @override
  String get dashboardQuickActions => 'Quick actions';

  @override
  String get dashboardNotices => 'Notices';

  @override
  String get dashboardNoticesEmpty => 'No pending notices';

  @override
  String get dashboardRectorSubtitle => 'Your institution at a glance';

  @override
  String get dashboardRectorStudents => 'Students';

  @override
  String get dashboardRectorStudentsHint => 'enrolled';

  @override
  String get dashboardRectorTeachers => 'Teachers';

  @override
  String get dashboardRectorTeachersHint => 'active';

  @override
  String get dashboardRectorSubjects => 'Subjects';

  @override
  String get dashboardRectorSubjectsHint => 'registered';

  @override
  String get dashboardRectorGroups => 'Groups';

  @override
  String get dashboardRectorGroupsHint => 'active';

  @override
  String get dashboardRectorActivePeriod => 'Active academic period';

  @override
  String get dashboardRectorInProgress => 'In progress';

  @override
  String get dashboardRectorNoPeriod => 'No period defined';

  @override
  String get dashboardRectorQaEnroll => 'Enroll a student';

  @override
  String get dashboardRectorQaTeacher => 'Add a teacher';

  @override
  String get dashboardRectorQaSubjects => 'Manage subjects';

  @override
  String get dashboardRectorQaGrades => 'View grades';

  @override
  String get dashboardRectorSummary => 'Institution summary';

  @override
  String get dashboardRectorTotalPeriods => 'Total periods';

  @override
  String get dashboardTeacherSubtitle => 'Your courses and activities';

  @override
  String get dashboardTeacherActiveCourses => 'Active courses';

  @override
  String get dashboardTeacherThisPeriod => 'this period';

  @override
  String get dashboardTeacherTotalCourses => 'Total courses';

  @override
  String get dashboardTeacherAssigned => 'assigned';

  @override
  String get dashboardTeacherGroups => 'Groups';

  @override
  String get dashboardTeacherGroupsHint => 'in your care';

  @override
  String get dashboardTeacherMyActive => 'My active courses';

  @override
  String dashboardTeacherCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# courses',
      one: '# course',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTeacherNoActive =>
      'You have no active courses this period';

  @override
  String dashboardTeacherGroup(String name) {
    return 'Group $name';
  }

  @override
  String get dashboardTeacherQaCourses => 'View my courses';

  @override
  String get dashboardTeacherQaActivity => 'Create activity';

  @override
  String get dashboardTeacherQaGrade => 'Record a grade';

  @override
  String get dashboardTeacherSummary => 'Summary';

  @override
  String get dashboardStudentSubtitle => 'Your academic progress';

  @override
  String get dashboardStudentAverage => 'Overall average';

  @override
  String get dashboardStudentRecorded => 'Grades recorded';

  @override
  String get dashboardStudentGrade => 'Grade level';

  @override
  String get dashboardStudentGroup => 'Group';

  @override
  String get dashboardStudentLatest => 'Latest grades';

  @override
  String get dashboardStudentNoGrades => 'No grades yet';

  @override
  String get dashboardStudentSubjectFallback => 'Subject';

  @override
  String get dashboardStudentInfo => 'My information';

  @override
  String get dashboardStudentDocument => 'ID number';

  @override
  String get dashboardStudentEnrolled => 'Enrolled';

  @override
  String get dashboardStudentInstitution => 'Institution';

  @override
  String get dashboardStudentCalendar => 'Academic calendar';

  @override
  String get dashboardStudentCalendarHint => 'Check events and important dates';

  @override
  String dashboardParentViewing(String name) {
    return 'Viewing $name';
  }

  @override
  String get dashboardAdminSubtitle => 'Global administration panel';

  @override
  String get dashboardAdminInstitutions => 'Active institutions';

  @override
  String dashboardAdminInstitutionsHint(int count, String suspended) {
    return '$count registered · $suspended suspended';
  }

  @override
  String get dashboardAdminPending => 'Pending requests';

  @override
  String get dashboardAdminPendingHint => 'awaiting review';

  @override
  String get dashboardAdminApproved => 'Approved requests';

  @override
  String dashboardAdminApprovedHint(int count) {
    return '$count rejected';
  }

  @override
  String get dashboardAdminUsers => 'Total users';

  @override
  String dashboardAdminUsersHint(int count) {
    return '$count active';
  }

  @override
  String get dashboardAdminRequestsPanel => 'Access requests';

  @override
  String get dashboardAdminRejected => 'Rejected';

  @override
  String get dashboardAdminUsersByRole => 'Users by role';

  @override
  String get dashboardAdminOthers => 'Others';

  @override
  String get dashboardAdminRecentInstitutions => 'Latest institutions';

  @override
  String get dashboardAdminNoInstitutions => 'No institutions yet';

  @override
  String get dashboardAdminStatusActive => 'Active';

  @override
  String get dashboardAdminStatusSuspended => 'Suspended';

  @override
  String get dashboardAdminRecentActivity => 'Recent activity';

  @override
  String get dashboardAdminNoActivity => 'No recent activity';

  @override
  String get dashboardAdminDelivered => 'Delivered';

  @override
  String get dashboardAdminFailed => 'Delivery failed';

  @override
  String get dashboardAppSummary => 'Summary';

  @override
  String get dashboardAppMyPerformance => 'My performance';

  @override
  String get dashboardAppMyChildren => 'My children';

  @override
  String get dashboardAppSystemSummary => 'System summary';

  @override
  String get dashboardAppPeriods => 'Academic periods';

  @override
  String get dashboardAppAnalyticsStat => 'Analytics';

  @override
  String get dashboardAppAnalyticsView => 'View';

  @override
  String get dashboardAppMyCourses => 'My courses';

  @override
  String get dashboardAppStudentsStat => 'Students';

  @override
  String get dashboardAppPendingActivities => 'Activities pending submission';

  @override
  String get dashboardAppInstitutionsStat => 'Institutions';

  @override
  String get dashboardAppPendingRequests => 'Pending requests';

  @override
  String get dashboardAppRegisteredUsers => 'Registered users';

  @override
  String get dashboardAppContactAdmin =>
      'Contact the administrator to link your child\'s account';

  @override
  String get dashboardAppRStaff => 'Teaching staff';

  @override
  String get dashboardAppRStaffSub =>
      'Manage teachers and administrative staff';

  @override
  String get dashboardAppRAcademic => 'Academic management';

  @override
  String get dashboardAppRAcademicSub => 'Periods, grades and courses';

  @override
  String get dashboardAppRGrades => 'Grades';

  @override
  String get dashboardAppRGradesSub => 'Review grades and performance';

  @override
  String get dashboardAppRAnalytics => 'Institutional analytics';

  @override
  String get dashboardAppRAnalyticsSub => 'Statistics and performance reports';

  @override
  String get dashboardAppRCalendar => 'Institutional calendar';

  @override
  String get dashboardAppRCalendarSub => 'Events and important dates';

  @override
  String get dashboardAppTCourses => 'My courses';

  @override
  String get dashboardAppTCoursesSub => 'View and manage your groups';

  @override
  String get dashboardAppTActivities => 'Activities';

  @override
  String get dashboardAppTActivitiesSub =>
      'Assignments, forums and assessments';

  @override
  String get dashboardAppTGrades => 'Grading';

  @override
  String get dashboardAppTGradesSub => 'Record and review grades';

  @override
  String get dashboardAppTForum => 'Forum';

  @override
  String get dashboardAppTForumSub => 'Discussion with students';

  @override
  String get dashboardAppTCalendar => 'Calendar';

  @override
  String get dashboardAppTCalendarSub => 'Academic events and dates';

  @override
  String get dashboardAppEGrades => 'My grades';

  @override
  String get dashboardAppEGradesSub => 'See grades by subject';

  @override
  String get dashboardAppEActivities => 'Activities';

  @override
  String get dashboardAppEActivitiesSub =>
      'Assignments and pending submissions';

  @override
  String get dashboardAppEForum => 'Forum';

  @override
  String get dashboardAppEForumSub => 'Course discussions';

  @override
  String get dashboardAppECalendar => 'Calendar';

  @override
  String get dashboardAppECalendarSub => 'Academic events and dates';

  @override
  String get dashboardAppPGrades => 'View grades';

  @override
  String get dashboardAppPGradesSub =>
      'Your children\'s grades and performance';

  @override
  String get dashboardAppPActivities => 'Activities';

  @override
  String get dashboardAppPActivitiesSub =>
      'Your children\'s assignments and assessments';

  @override
  String get dashboardAppPCalendar => 'School calendar';

  @override
  String get dashboardAppPCalendarSub => 'Events, assessments and dates';

  @override
  String get dashboardAppPChat => 'Chat';

  @override
  String get dashboardAppPChatSub => 'Communication with teachers';

  @override
  String get dashboardAppSInstitutions => 'Institutions';

  @override
  String get dashboardAppSInstitutionsSub =>
      'Manage all registered institutions';

  @override
  String get dashboardAppSRequests => 'Requests';

  @override
  String get dashboardAppSRequestsSub =>
      'Approve or reject new institution requests';

  @override
  String get dashboardAppSUsers => 'Users';

  @override
  String get dashboardAppSUsersSub => 'View and create user accounts';

  @override
  String get dashboardAppSSettings => 'Settings';

  @override
  String get dashboardAppSSettingsSub => 'System and profile settings';
}
