// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'صوتي';

  @override
  String get appSlogan => 'صوتي مسموع';

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_confirm => 'تأكيد';

  @override
  String get common_retry => 'إعادة المحاولة';

  @override
  String get common_save => 'حفظ';

  @override
  String get common_delete => 'حذف';

  @override
  String get common_close => 'إغلاق';

  @override
  String get common_loading => 'جاري التحميل...';

  @override
  String get common_error => 'حدث خطأ غير متوقع';

  @override
  String get common_offline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get common_pullToRefresh => 'اسحب للتحديث';

  @override
  String get common_seeAll => 'عرض الكل';

  @override
  String get common_search => 'بحث...';

  @override
  String get common_filter => 'تصفية';

  @override
  String get common_all => 'الكل';

  @override
  String get common_active => 'نشط';

  @override
  String get common_closed => 'مغلق';

  @override
  String get common_draft => 'مسودة';

  @override
  String get nav_home => 'الرئيسية';

  @override
  String get nav_polls => 'استطلاعات';

  @override
  String get nav_petitions => 'عرائض';

  @override
  String get nav_groups => 'مجموعات';

  @override
  String get nav_notifications => 'إشعارات';

  @override
  String get nav_profile => 'الملف الشخصي';

  @override
  String get auth_login => 'تسجيل الدخول';

  @override
  String get auth_register => 'إنشاء حساب';

  @override
  String get auth_email => 'البريد الإلكتروني';

  @override
  String get auth_password => 'كلمة المرور';

  @override
  String get auth_username => 'اسم المستخدم';

  @override
  String get auth_firstName => 'الاسم الشخصي';

  @override
  String get auth_lastName => 'الاسم العائلي';

  @override
  String get auth_loginSubtitle => 'سجل دخولك لتجعل صوتك مسموعاً';

  @override
  String get auth_registerSubtitle => 'أنشئ حسابك المدني في صوتي';

  @override
  String get auth_noAccount => 'ليس لديك حساب؟ سجل الآن';

  @override
  String get auth_hasAccount => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get auth_logout => 'تسجيل الخروج';

  @override
  String get auth_logoutConfirm => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get auth_accountSuspended => 'الحساب معلق';

  @override
  String get auth_accountSuspendedMsg =>
      'تم تعليق حسابك من قِبل الإدارة. يرجى التواصل مع الدعم الفني.';

  @override
  String get auth_accountPending => 'الحساب في انتظار التفعيل';

  @override
  String get auth_accountPendingMsg =>
      'حسابك في انتظار موافقة المسؤول. لا يلزم أي رابط تفعيل عبر البريد الإلكتروني؛ سيقوم المسؤول بتفعيل حسابك قريباً.';

  @override
  String get auth_invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get auth_duplicateUser =>
      'البريد الإلكتروني أو اسم المستخدم مستخدم بالفعل.';

  @override
  String get poll_createTitle => 'إنشاء استطلاع رأي';

  @override
  String get poll_editTitle => 'تعديل الاستطلاع';

  @override
  String get poll_question => 'السؤال أو العنوان';

  @override
  String get poll_description => 'الوصف (اختياري)';

  @override
  String get poll_options => 'خيارات التصويت';

  @override
  String get poll_addOption => 'إضافة خيار';

  @override
  String get poll_endDate => 'تاريخ الانتهاء';

  @override
  String get poll_vote => 'تصويت';

  @override
  String get poll_voted => 'تم التصويت';

  @override
  String get poll_results => 'النتائج';

  @override
  String poll_totalVotes(int count) {
    return '$count صوت';
  }

  @override
  String get poll_voteSuccess => 'تم تسجيل تصويتك بنجاح!';

  @override
  String get poll_alreadyVoted => 'لقد قمت بالتصويت في هذا الاستطلاع مسبقاً.';

  @override
  String get poll_closedNotice => 'هذا الاستطلاع مغلق.';

  @override
  String get poll_resultsAfterClosure =>
      'ستكون النتائج متاحة بعد إغلاق الاستطلاع.';

  @override
  String get poll_voteToSeeResults => 'صوّت للاطلاع على النتائج المباشرة.';

  @override
  String get poll_participants => 'المشاركون';

  @override
  String get poll_participantsHidden =>
      'أسماء المشاركين مخفية في هذا الاستطلاع.';

  @override
  String get poll_empty => 'لم يتم العثور على أي استطلاع.';

  @override
  String get poll_publish => 'نشر الاستطلاع';

  @override
  String get poll_close => 'إغلاق الاستطلاع';

  @override
  String get petition_createTitle => 'إطلاق عريضة جديدة';

  @override
  String get petition_title => 'عنوان العريضة';

  @override
  String get petition_description => 'تفاصيل العريضة';

  @override
  String get petition_targetSignatures => 'الهدف من التوقيعات';

  @override
  String get petition_sign => 'توقيع العريضة';

  @override
  String get petition_signed => 'تم التوقيع';

  @override
  String get petition_signSuccess => 'تم تسجيل توقيعك بنجاح!';

  @override
  String get petition_alreadySigned => 'لقد وقعت على هذه العريضة بالفعل.';

  @override
  String petition_progress(int current, int target) {
    return '$current من $target توقيع';
  }

  @override
  String petition_totalSignatures(int count) {
    return '$count توقيع';
  }

  @override
  String get petition_closedNotice => 'هذه العريضة مغلقة.';

  @override
  String get petition_empty => 'لم يتم العثور على أي عريضة.';

  @override
  String get petition_publish => 'نشر العريضة';

  @override
  String get petition_close => 'إغلاق العريضة';

  @override
  String get profile_settings => 'الإعدادات';

  @override
  String get profile_language => 'اللغة';

  @override
  String get profile_french => 'Français (الفرنسية)';

  @override
  String get profile_arabic => 'العربية';

  @override
  String get profile_english => 'English (الإنجليزية)';

  @override
  String get profile_myActivity => 'نشاطي';

  @override
  String get profile_myPolls => 'استطلاعاتي';

  @override
  String get profile_myPetitions => 'عرائضي';

  @override
  String get profile_myGroups => 'مجموعاتي';

  @override
  String get realtime_connected => 'البث المباشر متصل';

  @override
  String get realtime_reconnecting => 'جارٍ إعادة الاتصال المباشر...';

  @override
  String get realtime_disconnected => 'البث المباشر غير متصل';
}
