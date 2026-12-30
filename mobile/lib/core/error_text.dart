import '../data/api_client.dart';
import '../data/auth_gateway.dart';
import '../l10n/app_localizations.dart';

/// The message for the user. Technical details never reach the screen.
String errorText(AppText t, Object error) => switch (error) {
  AuthFailure(:final error) => switch (error) {
    AuthError.wrongCode => t.errWrongCode,
    AuthError.codeExpired => t.errCodeExpired,
    AuthError.credentials => t.errCredentials,
    AuthError.alreadyRegistered => t.errRegistered,
    AuthError.phoneUnknown => t.errPhoneUnknown,
    AuthError.emailUnknown => t.errEmailUnknown,
    AuthError.tooManyRequests => t.errTooMany,
    AuthError.network => t.errNetwork,
    AuthError.deactivated => t.errDeactivated,
    AuthError.notAvailable => t.errNotAvailable,
    AuthError.notConfigured => t.errNotConfigured,
    AuthError.unknown => t.errUnknown,
  },
  ApiFailure(:final code) => switch (code) {
    'network' => t.errNetwork,
    'already_registered' => t.errRegistered,
    'account_deactivated' => t.errDeactivated,
    'email_not_verified' => t.emailNotVerified,
    'too_many_requests' => t.errTooMany,
    'last_administrator' => t.errLastAdministrator,
    _ => t.errUnknown,
  },
  _ => t.errUnknown,
};
