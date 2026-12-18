import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ClinicQ ki saari English / Urdu language yahan hai.

Future<void> setClinicLanguage(bool urdu) async {
  clinicQUrdu.value = urdu;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('clinicq_urdu', urdu);
}

/// Poori app ki language. false = English, true = Urdu.
/// Settings se change hoti hai aur saari screens foran update ho jati hain.
final ValueNotifier<bool> clinicQUrdu = ValueNotifier<bool>(false);

/// Saare alfaaz ek jagah. Nayi screen bane to uske alfaaz yahan add honge,
/// taaki English aur Urdu dono hamesha mukammal rahen.
class AppStrings {
  final bool urdu;
  const AppStrings(this.urdu);

  String get tagline =>
      urdu ? 'اسمارٹ قطار اور اپائنٹمنٹ' : 'Smart Queue & Appointments';
  String get welcome =>
      urdu ? 'کلینک کیو میں خوش آمدید' : 'Welcome to ClinicQ';
  String get welcomeSubtitle => urdu
      ? 'اب قطار میں کھڑے ہونے کی ضرورت نہیں۔ ٹوکن لیں، اپنی باری دیکھیں اور وقت پر پہنچیں۔'
      : 'No more standing in line. Take a token, watch your turn, and arrive on time.';
  String get takeToken => urdu ? 'ٹوکن لیں' : 'Take a Token';
  String get takeTokenSubtitle => urdu
      ? 'گھر سے یا کلینک آ کر بک کریں۔ اکاؤنٹ کی ضرورت نہیں۔'
      : 'Book from home or at the clinic. No account needed.';
  String get trackToken => urdu ? 'میری باری دیکھیں' : 'Track My Token';
  String get trackTokenSubtitle => urdu
      ? 'اپنی قطار کی صورتحال اور اندازاً انتظار کا وقت دیکھیں۔'
      : 'See your live queue position and estimated wait.';
  String get publicDisplay => urdu ? 'عوامی اسکرین' : 'Public Display';
  String get publicDisplaySubtitle => urdu
      ? 'ہر ڈاکٹر کا موجودہ ٹوکن نمبر۔'
      : 'Now-serving numbers for every doctor.';
  String get staffLogin => urdu ? 'عملے کا لاگ ان' : 'Staff Login';
  String get staffLoginSubtitle => urdu
      ? 'ریسپشنسٹ، ڈاکٹر اور ایڈمن یہاں سائن ان کریں۔'
      : 'Receptionist, doctor and admin sign in here.';
  String get emergencyNote => urdu
      ? 'ایمرجنسی ہے؟ براہ کرم سیدھا ریسپشن ڈیسک پر جائیں۔ عملہ آپ کو ترجیحی ٹوکن دے گا۔'
      : 'Emergency? Please go straight to the reception desk. Staff will issue a priority token.';
  String get settings => urdu ? 'ترتیبات' : 'Settings';
  String get language => urdu ? 'زبان' : 'Language';
  String get languageSubtitle => urdu
      ? 'ایپ کی زبان منتخب کریں۔ تبدیلی فوراً پوری ایپ میں نظر آئے گی۔'
      : 'Choose the app language. The change applies to the whole app instantly.';
  String get english => 'English';
  String get urduLanguage => 'اردو';
  String get welcomeBack => urdu ? 'خوش آمدید' : 'Welcome back';
  String get staffLoginHint => urdu
      ? 'کلینک کی قطار سنبھالنے کے لیے اپنے عملے کے اکاؤنٹ سے سائن ان کریں۔'
      : 'Sign in with your staff account to manage the clinic queue.';
  String get role => urdu ? 'کردار' : 'Role';
  String get receptionist => urdu ? 'ریسپشنسٹ' : 'Receptionist';
  String get doctor => urdu ? 'ڈاکٹر' : 'Doctor';
  String get admin => urdu ? 'ایڈمن' : 'Admin';
  String get email => urdu ? 'ای میل ایڈریس' : 'Email address';
  String get password => urdu ? 'پاس ورڈ' : 'Password';
  String get forgotPassword => urdu ? 'پاس ورڈ بھول گئے؟' : 'Forgot password?';
  String get signIn => urdu ? 'سائن ان کریں' : 'Sign In';
  String get patientNoAccount => urdu
      ? 'مریضوں کو اکاؤنٹ کی ضرورت نہیں۔ وہ ہوم اسکرین سے براہ راست ٹوکن لے اور اپنی باری دیکھ سکتے ہیں۔'
      : 'Patients do not need an account. They can take and track a token directly from the home screen.';
  String get comingWithFirebase => urdu
      ? 'یہ سہولت اگلے مرحلے میں فائر بیس کے ساتھ جڑے گی۔'
      : 'This will be connected with Firebase in the next step.';
  String get passwordResetComing => urdu
      ? 'پاس ورڈ دوبارہ ترتیب دینے کی سہولت فائر بیس کے ساتھ جڑے گی۔'
      : 'Password reset will be connected with Firebase.';

  String get enterEmailPassword => urdu
      ? 'براہ کرم ای میل اور پاس ورڈ دونوں لکھیں۔'
      : 'Please enter both email and password.';
  String get invalidCredentials => urdu
      ? 'ای میل یا پاس ورڈ درست نہیں ہے۔'
      : 'Email or password is incorrect.';
  String get staffProfileNotFound => urdu
      ? 'آپ کا عملے کا پروفائل نہیں ملا۔ ایڈمن سے رابطہ کریں۔'
      : 'Your staff profile was not found. Please contact the admin.';
  String get wrongPortal => urdu
      ? 'یہ اکاؤنٹ اس کردار کے لیے نہیں ہے۔ درست کردار منتخب کریں۔'
      : 'This account is not for the selected role. Please choose the correct role.';
  String get loginFailed => urdu
      ? 'لاگ ان نہیں ہو سکا۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔'
      : 'Sign in failed. Check your internet and try again.';
  String get enterEmailFirst => urdu
      ? 'پہلے اپنا ای میل ایڈریس لکھیں۔'
      : 'Enter your email address first.';
  String get resetEmailSent => urdu
      ? 'پاس ورڈ دوبارہ ترتیب دینے کا لنک آپ کے ای میل پر بھیج دیا گیا ہے۔'
      : 'A password reset link has been sent to your email.';
  String get dashboard => urdu ? 'ڈیش بورڈ' : 'Dashboard';
  String get signedInAs => urdu ? 'آپ اس حیثیت سے سائن ان ہیں' : 'You are signed in as';
  String get signOut => urdu ? 'سائن آؤٹ کریں' : 'Sign Out';
  String get dashboardComing => urdu
      ? 'قطار کا ڈیش بورڈ اگلے مرحلے میں بنے گا۔'
      : 'The queue dashboard will be built in the next phase.';

  String get chooseDoctor => urdu ? 'ڈاکٹر منتخب کریں' : 'Choose a Doctor';
  String get patientName => urdu ? 'مریض کا نام' : 'Patient Name';
  String get phoneNumber => urdu ? 'موبائل نمبر' : 'Mobile Number';
  String get getToken => urdu ? 'ٹوکن حاصل کریں' : 'Get Token';
  String get noDoctors => urdu
      ? 'ابھی کوئی ڈاکٹر دستیاب نہیں ہے۔ براہ کرم بعد میں دوبارہ کوشش کریں۔'
      : 'No doctor is available right now. Please try again later.';
  String get enterNamePhone => urdu
      ? 'براہ کرم نام اور درست موبائل نمبر لکھیں۔'
      : 'Please enter your name and a valid mobile number.';
  String get selectDoctorFirst => urdu
      ? 'پہلے ڈاکٹر منتخب کریں۔'
      : 'Please select a doctor first.';
  String get tokenCreated => urdu ? 'آپ کا ٹوکن بن گیا ہے' : 'Your Token Is Ready';
  String get yourTokenNumber => urdu ? 'آپ کا ٹوکن نمبر' : 'Your Token Number';
  String get room => urdu ? 'کمرہ' : 'Room';
  String get queuePosition => urdu ? 'قطار میں آپ کی پوزیشن' : 'Your Queue Position';
  String get estimatedWait => urdu ? 'متوقع انتظار' : 'Estimated Wait';
  String get minutes => urdu ? 'منٹ' : 'minutes';
  String get nowServing => urdu ? 'ابھی یہ نمبر چل رہا ہے' : 'Now Serving';
  String get status => urdu ? 'حالت' : 'Status';
  String get waiting => urdu ? 'انتظار میں' : 'Waiting';
  String get called => urdu ? 'بلایا گیا ہے' : 'Called';
  String get completed => urdu ? 'مکمل' : 'Completed';
  String get cancelled => urdu ? 'منسوخ' : 'Cancelled';
  String get noShow => urdu ? 'حاضر نہیں ہوا' : 'No Show';
  String get cancelToken => urdu ? 'ٹوکن منسوخ کریں' : 'Cancel Token';
  String get tokenCancelled => urdu ? 'ٹوکن منسوخ ہو گیا ہے۔' : 'Token cancelled.';
  String get noTokenYet => urdu
      ? 'ابھی آپ کا کوئی ٹوکن نہیں ہے۔ پہلے ٹوکن حاصل کریں۔'
      : 'You do not have a token yet. Please take a token first.';
  String get alreadyHaveToken => urdu
      ? 'اس نمبر پر آج اس ڈاکٹر کا ٹوکن پہلے سے موجود ہے۔'
      : 'A token for this doctor already exists today on this number.';
  String get somethingWrong => urdu
      ? 'کچھ مسئلہ ہو گیا۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔'
      : 'Something went wrong. Check your internet and try again.';
  String get trackLive => urdu ? 'لائیو حالت دیکھیں' : 'Track Live Status';
  String get addDoctor => urdu ? 'ڈاکٹر شامل کریں' : 'Add Doctor';
  String get doctors => urdu ? 'ڈاکٹرز' : 'Doctors';
  String get specialization => urdu ? 'مہارت' : 'Specialization';
  String get tokensPerHour => urdu ? 'فی گھنٹہ ٹوکن' : 'Tokens Per Hour';
  String get available => urdu ? 'دستیاب' : 'Available';
  String get save => urdu ? 'محفوظ کریں' : 'Save';
  String get doctorAdded => urdu ? 'ڈاکٹر شامل ہو گیا ہے۔' : 'Doctor added.';
  String get fillDoctorFields => urdu
      ? 'براہ کرم ڈاکٹر کی تمام معلومات لکھیں۔'
      : 'Please fill in all doctor details.';
  String get yourTurnNear => urdu
      ? 'آپ کی باری قریب ہے، براہ کرم تیار رہیں۔'
      : 'Your turn is near. Please stay ready.';
  String get pleaseWait => urdu ? 'براہ کرم انتظار کریں' : 'Please Wait';

  String get todayQueue => urdu ? 'آج کی قطار' : "Today's Queue";
  String get callNext => urdu ? 'اگلا بلائیں' : 'Call Next';
  String get complete => urdu ? 'مکمل کریں' : 'Complete';
  String get markNoShow => urdu ? 'حاضر نہیں' : 'No Show';
  String get emergencyToken => urdu ? 'ایمرجنسی ٹوکن' : 'Emergency Token';
  String get walkInToken => urdu ? 'واک اِن ٹوکن' : 'Walk-in Token';
  String get emergency => urdu ? 'ایمرجنسی' : 'Emergency';
  String get emergencyReason => urdu ? 'ایمرجنسی کی وجہ' : 'Emergency Reason';
  String get queueEmpty => urdu ? 'قطار خالی ہے۔ کوئی مریض انتظار میں نہیں ہے۔' : 'The queue is empty. No patient is waiting.';
  String get tokenCalled => urdu ? 'مریض کو بلا لیا گیا ہے۔' : 'Patient called.';
  String get visitCompleted => urdu ? 'ملاقات مکمل ہو گئی ہے۔' : 'Visit completed.';
  String get markedNoShow => urdu ? 'مریض کو حاضر نہیں لکھ دیا گیا ہے۔' : 'Patient marked as no show.';
  String get requeue => urdu ? 'دوبارہ قطار میں ڈالیں' : 'Re-queue';
  String get missedPatients => urdu ? 'چھوٹے ہوئے مریض' : 'Missed Patients';
  String get requeued => urdu ? 'مریض کو نئے ٹوکن کے ساتھ دوبارہ قطار میں ڈال دیا گیا ہے۔' : 'Patient re-queued with a new token number.';
  String get yourTurnNow => urdu ? 'آپ کی باری آ گئی ہے۔ براہ کرم کمرے میں جائیں۔' : 'It is your turn now. Please go to the room.';
  String get waitingCount => urdu ? 'انتظار میں' : 'Waiting';
  String get doneToday => urdu ? 'آج مکمل' : 'Done Today';
  String get issueToken => urdu ? 'ٹوکن دیں' : 'Issue Token';
  String get cancel => urdu ? 'منسوخ کریں' : 'Cancel';

  String get live => urdu ? 'لائیو' : 'LIVE';
  String get nextToken => urdu ? 'اگلا ٹوکن' : 'Next Token';
  String get notAvailable => urdu ? 'دستیاب نہیں' : 'Not Available';
  String get reports => urdu ? 'رپورٹس' : 'Reports';
  String get reportsSubtitle => urdu ? 'آج کے مریض، اوسط انتظار اور مصروف وقت دیکھیں۔' : 'See today’s patients, average wait and peak hour.';
  String get today => urdu ? 'آج' : 'Today';
  String get yesterday => urdu ? 'کل' : 'Yesterday';
  String get totalPatients => urdu ? 'کل مریض' : 'Total Patients';
  String get averageWait => urdu ? 'اوسط انتظار' : 'Average Wait';
  String get averageWaitHint => urdu ? 'ٹوکن ملنے سے بلائے جانے تک کا اوسط وقت۔' : 'Average time from token issue until the patient is called.';
  String get peakHour => urdu ? 'سب سے مصروف گھنٹہ' : 'Peak Hour';
  String get peakHourHint => urdu ? 'جس گھنٹے میں سب سے زیادہ ٹوکن جاری ہوئے۔' : 'The hour when the most tokens were issued.';
  String get tokenSources => urdu ? 'ٹوکن کہاں سے لیے گئے' : 'Token Sources';
  String get tokenSourcesHint => urdu ? 'واک اِن کلینک سے اور ریموٹ گھر سے لیے گئے ٹوکن ہیں۔' : 'Walk-in tokens are issued at the clinic and remote tokens from home.';
  String get remoteToken => urdu ? 'ریموٹ ٹوکن' : 'Remote Token';
  String get doctorReport => urdu ? 'ڈاکٹر کے حساب سے رپورٹ' : 'Doctor-wise Report';
  String get noReportData => urdu ? 'اس دن کے لیے ابھی کوئی ٹوکن موجود نہیں ہے۔' : 'No tokens are available for this day yet.';
  String get tokens => urdu ? 'ٹوکن' : 'tokens';

  String get onBreak => urdu ? 'وقفے پر ہیں' : 'On Break';
  String get onLeave => urdu ? 'چھٹی پر ہیں' : 'On Leave';
  String get offDuty => urdu ? 'ڈیوٹی پر نہیں' : 'Off Duty';
  String get allDoctors => urdu ? 'تمام ڈاکٹرز' : 'All Doctors';
  String get availableOnly => urdu ? 'صرف دستیاب' : 'Available Only';
  String get searchDoctor => urdu ? 'ڈاکٹر تلاش کریں' : 'Search doctor';
  String get todayTiming => urdu ? 'آج کا وقت' : "Today's Timing";
  String get noTimingSet => urdu ? 'وقت مقرر نہیں' : 'No timing set';
  String get closedToday => urdu ? 'آج بند ہے' : 'Closed today';
  String get backAt => urdu ? 'واپسی' : 'Back at';
  String get backOn => urdu ? 'واپسی' : 'Back on';
  String get manageDoctors => urdu ? 'ڈاکٹرز سنبھالیں' : 'Manage Doctors';
  String get manageDoctorsSubtitle => urdu ? 'ہر ڈاکٹر کی دستیابی، وقفہ، چھٹی اور ہفتہ وار وقت مقرر کریں۔' : 'Set each doctor’s availability, break, leave and weekly timing.';
  String get doctorName => urdu ? 'ڈاکٹر کا نام' : 'Doctor Name';
  String get editDoctor => urdu ? 'ڈاکٹر کی معلومات بدلیں' : 'Edit Doctor';
  String get doctorSaved => urdu ? 'ڈاکٹر کی معلومات محفوظ ہو گئیں۔' : 'Doctor details saved.';
  String get statusUpdated => urdu ? 'حالت بدل دی گئی ہے۔' : 'Status updated.';
  String get weeklyTimetable => urdu ? 'ہفتہ وار وقت' : 'Weekly Timetable';
  String get timetableSaved => urdu ? 'ہفتہ وار وقت محفوظ ہو گیا ہے۔' : 'Weekly timetable saved.';
  String get breakFor => urdu ? 'کتنی دیر کا وقفہ؟' : 'Break for how long?';
  String get leaveFor => urdu ? 'کتنی دیر کی چھٹی؟' : 'Leave for how long?';
  String get minutesShort => urdu ? 'منٹ' : 'min';
  String get oneHour => urdu ? '1 گھنٹہ' : '1 hour';
  String get todayOnly => urdu ? 'صرف آج' : 'Today only';
  String get untilTomorrow => urdu ? 'کل تک' : 'Until tomorrow';
  String get threeDays => urdu ? '3 دن' : '3 days';
  String get markAvailable => urdu ? 'دستیاب کریں' : 'Mark Available';
  String get startTime => urdu ? 'شروع' : 'Start';
  String get endTime => urdu ? 'ختم' : 'End';
  String get noDoctorFound => urdu ? 'کوئی ڈاکٹر نہیں ملا۔' : 'No doctor found.';
  String get permanentDoctorsHint => urdu ? 'ڈاکٹر ایک بار شامل کریں۔ روزانہ صرف اس کی حالت بدلیں: دستیاب، وقفہ، چھٹی یا ڈیوٹی ختم۔' : 'Add each doctor once. Every day, only change the status: available, break, leave or off duty.';
  String get doctorUnavailableHint => urdu ? 'یہ ڈاکٹر اس وقت ٹوکن نہیں لے رہے۔' : 'This doctor is not taking tokens right now.';

  // Phase 7: teenon roles ke alag dashboards.
  String get tokenDesk => urdu ? 'ٹوکن ڈیسک' : 'Token Desk';
  String get tokenDeskSubtitle => urdu
      ? 'مریضوں کو واک اِن اور ایمرجنسی ٹوکن دیں، اور قطار دیکھیں۔'
      : 'Issue walk-in and emergency tokens and watch every queue.';
  String get myQueue => urdu ? 'میری قطار' : 'My Queue';
  String get myQueueSubtitle => urdu
      ? 'صرف آپ کے مریض۔ اگلا مریض بلائیں اور ملاقات مکمل کریں۔'
      : 'Only your patients. Call the next patient and complete visits.';
  String get adminPanel => urdu ? 'ایڈمن پینل' : 'Admin Panel';
  String get adminPanelSubtitle => urdu
      ? 'کلینک کا انتظام: ڈاکٹرز، رپورٹس اور عوامی اسکرین۔'
      : 'Clinic management: doctors, reports and the public display.';
  String get callNextDoctorJob => urdu
      ? 'اگلا مریض بلانا اور ملاقات مکمل کرنا ڈاکٹر کا کام ہے، اس لیے یہ بٹن یہاں نہیں ہیں۔'
      : 'Calling the next patient and completing a visit is the doctor’s job, so those buttons are not here.';
  String get tokensReceptionistJob => urdu
      ? 'ٹوکن ریسپشن ڈیسک سے جاری ہوتے ہیں۔ آپ صرف اپنی قطار چلائیں۔'
      : 'Tokens are issued at the reception desk. You only run your own queue.';
  String get adminNoQueueNote => urdu
      ? 'ایڈمن قطار نہیں چلاتا۔ ٹوکن ریسپشن دیتا ہے اور مریض ڈاکٹر بلاتا ہے۔'
      : 'Admin does not run the queue. Reception issues tokens and the doctor calls patients.';
  String get selectDoctorProfile =>
      urdu ? 'اپنا ڈاکٹر پروفائل منتخب کریں' : 'Select Your Doctor Profile';
  String get selectDoctorProfileSubtitle => urdu
      ? 'یہ صرف ایک بار کرنا ہے۔ اس کے بعد آپ کو صرف اپنی قطار نظر آئے گی۔'
      : 'You only do this once. After that you will see only your own queue.';
  String get doctorProfileSaved =>
      urdu ? 'آپ کا پروفائل محفوظ ہو گیا ہے۔' : 'Your profile has been saved.';
  String get doctorProfileMissing => urdu
      ? 'آپ سے جڑا ہوا ڈاکٹر پروفائل نہیں ملا۔ دوبارہ منتخب کریں۔'
      : 'Your linked doctor profile was not found. Please select it again.';
  String get selectAgain => urdu ? 'دوبارہ منتخب کریں' : 'Select Again';
  String get myStatus => urdu ? 'میری حالت' : 'My Status';
  String get takeBreak => urdu ? 'وقفہ لیں' : 'Take a Break';
  String get goOffDuty => urdu ? 'ڈیوٹی ختم کریں' : 'Go Off Duty';
  String get leaveAdminOnly => urdu
      ? 'آپ چھٹی پر ہیں۔ چھٹی صرف ایڈمن بدل سکتا ہے۔'
      : 'You are on leave. Only the admin can change leave.';
  String get currentPatient => urdu ? 'موجودہ مریض' : 'Current Patient';
  String get clinicSummary => urdu ? 'کلینک کی صورتحال' : 'Clinic Summary';
  String get totalDoctors => urdu ? 'کل ڈاکٹرز' : 'Total Doctors';
  String get availableNow => urdu ? 'ابھی دستیاب' : 'Available Now';
  String get waitingToday => urdu ? 'آج انتظار میں' : 'Waiting Today';
  String get completedToday => urdu ? 'آج مکمل' : 'Completed Today';

  // Phase 8: mareez ki purani visits.
  String get myVisits => urdu ? 'میری ملاقاتیں' : 'My Visits';
  String get myVisitsSubtitle => urdu
      ? 'اپنے موبائل نمبر سے پرانے ٹوکن اور ملاقاتیں دیکھیں۔'
      : 'See your previous tokens and visits using your mobile number.';
  String get myVisitsHomeSubtitle => urdu
      ? 'پرانے ٹوکن، ڈاکٹر اور ملاقات کی حالت دیکھیں۔'
      : 'View previous tokens, doctors and visit status.';
  String get showMyVisits => urdu ? 'میری ملاقاتیں دکھائیں' : 'Show My Visits';
  String get enterPhoneForHistory => urdu
      ? 'وہی موبائل نمبر لکھیں جس سے آپ نے ٹوکن لیا تھا۔'
      : 'Enter the same mobile number you used to take a token.';
  String get enterValidPhone => urdu
      ? 'براہ کرم درست موبائل نمبر لکھیں۔'
      : 'Please enter a valid mobile number.';
  String get noVisitsFound => urdu
      ? 'اس موبائل نمبر پر کوئی ملاقات نہیں ملی۔'
      : 'No visits were found for this mobile number.';
  String get totalVisits => urdu ? 'کل ملاقاتیں' : 'Total Visits';

  // Phase 9: Settings aur Modern Grid home.
  String get appearance => urdu ? 'ظاہری شکل' : 'Appearance';
  String get homeStyle => urdu ? 'ہوم اسٹائل' : 'Home Style';
  String get modernGrid => urdu ? 'جدید گرڈ' : 'Modern Grid';
  String get modernGridSubtitle => urdu
      ? 'بڑا ٹوکن بٹن اور دو دو کارڈز والا نیا ڈیزائن۔'
      : 'New design with a big token button and two-column cards.';
  String get classicList => urdu ? 'کلاسک فہرست' : 'Classic List';
  String get classicListSubtitle => urdu
      ? 'پرانا ایک کے نیچے ایک کارڈ والا ڈیزائن۔'
      : 'The previous one-card-under-another design.';
  String get themeColor => urdu ? 'رنگ منتخب کریں' : 'Theme Color';
  String get textSize => urdu ? 'تحریر کا سائز' : 'Text Size';
  String get smallText => urdu ? 'چھوٹا' : 'Small';
  String get normalText => urdu ? 'عام' : 'Normal';
  String get largeText => urdu ? 'بڑا' : 'Large';
  String get myInformation => urdu ? 'میری معلومات' : 'My Information';
  String get myInformationSubtitle => urdu
      ? 'نام اور موبائل نمبر محفوظ کریں تاکہ ٹوکن لیتے وقت خود بھر جائیں۔'
      : 'Save your name and mobile number so token forms fill automatically.';
  String get saveInformation =>
      urdu ? 'معلومات محفوظ کریں' : 'Save Information';
  String get informationSaved =>
      urdu ? 'آپ کی معلومات محفوظ ہو گئی ہیں۔' : 'Your information has been saved.';
  String get clearInformation => urdu ? 'معلومات مٹائیں' : 'Clear Information';
  String get informationCleared =>
      urdu ? 'محفوظ معلومات مٹا دی گئی ہیں۔' : 'Saved information has been cleared.';
  String get turnAlert => urdu ? 'باری کی وارننگ' : 'Turn Alert';
  String get turnAlertSubtitle => urdu
      ? 'کتنے نمبر پہلے وارننگ آئے کہ آپ کی باری قریب ہے۔'
      : 'How many tokens before your turn the warning should appear.';
  String get tokensBefore => urdu ? 'نمبر پہلے' : 'tokens before';
  String get aboutClinicQ => urdu ? 'کلینک کیو کے بارے میں' : 'About ClinicQ';
  String get aboutClinicQSubtitle => urdu
      ? 'اسمارٹ قطار اور اپائنٹمنٹ سسٹم، ورژن 1.0'
      : 'Smart Queue & Appointment System, version 1.0';
  String get doctorsAvailableToday =>
      urdu ? 'آج دستیاب ڈاکٹرز' : 'Doctors Available';
  String get patientsWaitingNow =>
      urdu ? 'ابھی انتظار میں مریض' : 'Patients Waiting';
  String get whatDoYouNeed => urdu ? 'آپ کو کیا چاہیے؟' : 'What do you need?';

  // Phase 10: phone notifications.
  String get notifications => urdu ? 'نوٹیفکیشنز' : 'Notifications';
  String get notificationsSubtitle => urdu
      ? 'باری قریب آنے اور ڈاکٹر کے بلانے پر فون پر اطلاع ملے گی۔'
      : 'Get a phone alert when your turn is near and when the doctor calls you.';
  String get testNotification =>
      urdu ? 'ٹیسٹ نوٹیفکیشن بھیجیں' : 'Send Test Notification';
  String get testNotificationBody => urdu
      ? 'کلینک کیو نوٹیفکیشنز درست کام کر رہی ہیں۔'
      : 'ClinicQ notifications are working correctly.';
  String get notificationPermissionNeeded => urdu
      ? 'نوٹیفکیشن کی اجازت نہیں ملی۔ فون کی سیٹنگز سے اجازت دیں۔'
      : 'Notification permission was not granted. Allow it in phone settings.';

  // Phase 11: Admin staff control.
  String get manageStaff => urdu ? 'عملہ سنبھالیں' : 'Manage Staff';
  String get manageStaffSubtitle => urdu
      ? 'عملے کا نام، کردار اور ڈاکٹر پروفائل تبدیل کریں۔'
      : 'Change staff name, role and linked doctor profile.';
  String get staffMembers => urdu ? 'عملے کے افراد' : 'Staff Members';
  String get editStaff => urdu ? 'عملہ تبدیل کریں' : 'Edit Staff';
  String get staffName => urdu ? 'عملے کا نام' : 'Staff Name';
  String get linkedDoctorProfile =>
      urdu ? 'منسلک ڈاکٹر پروفائل' : 'Linked Doctor Profile';
  String get noDoctorProfile => urdu ? 'کوئی پروفائل نہیں' : 'No profile';
  String get saveChanges => urdu ? 'تبدیلیاں محفوظ کریں' : 'Save Changes';
  String get staffUpdated =>
      urdu ? 'عملے کی معلومات تبدیل ہو گئی ہیں۔' : 'Staff information updated.';
  String get cannotChangeOwnRole => urdu
      ? 'آپ اپنا ایڈمن کردار تبدیل نہیں کر سکتے۔'
      : 'You cannot change your own Admin role.';
  String get noStaffFound =>
      urdu ? 'کوئی عملہ نہیں ملا۔' : 'No staff members found.';
  String get newStaffNote => urdu
      ? 'نیا لاگ ان اکاؤنٹ Firebase میں بنتا ہے۔ یہاں موجود عملے کی معلومات تبدیل ہوتی ہیں۔'
      : 'New login accounts are created in Firebase. Here you manage existing staff.';

  String dayName(String dayKey) {
    switch (dayKey) {
      case 'mon':
        return urdu ? 'پیر' : 'Monday';
      case 'tue':
        return urdu ? 'منگل' : 'Tuesday';
      case 'wed':
        return urdu ? 'بدھ' : 'Wednesday';
      case 'thu':
        return urdu ? 'جمعرات' : 'Thursday';
      case 'fri':
        return urdu ? 'جمعہ' : 'Friday';
      case 'sat':
        return urdu ? 'ہفتہ' : 'Saturday';
      default:
        return urdu ? 'اتوار' : 'Sunday';
    }
  }

  String get showQrAtDesk => urdu ? 'یہ QR کوڈ استقبالیہ پر دکھائیں' : 'Show this QR code at the reception desk';
  String get scanQr => urdu ? 'QR اسکین کریں' : 'Scan QR Code';
  String get scanPatientQr => urdu ? 'مریض کا QR کوڈ اسکین کریں' : 'Scan the patient QR code';
  String get qrNotFound => urdu ? 'یہ QR کوڈ ClinicQ کا نہیں ہے' : 'This QR code is not a ClinicQ token';
  String get checkIn => urdu ? 'چیک اِن کریں' : 'Check In';
  String get checkedIn => urdu ? 'مریض چیک اِن ہو گیا' : 'Patient checked in';
  String get alreadyCheckedIn => urdu ? 'یہ مریض پہلے سے چیک اِن ہے' : 'This patient is already checked in';
  String get token => urdu ? 'ٹوکن' : 'Token';
  String get patient => urdu ? 'مریض' : 'Patient';

  String roleName(String role) {
    switch (role) {
      case 'Doctor':
        return doctor;
      case 'Admin':
        return admin;
      default:
        return receptionist;
    }
  }
}
