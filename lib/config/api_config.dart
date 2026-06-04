class ApiConfig {
  static const String baseUrl = 'https://inmo-next-seven.vercel.app';
  static const String apiUrl = '$baseUrl/api';
  static const String uploadUrl = '$apiUrl/upload';

  static const String login = '$apiUrl/auth/login';
  static const String register = '$apiUrl/auth/register';
  static const String logout = '$apiUrl/auth/logout';
  static const String me = '$apiUrl/auth/me';
  static const String properties = '$apiUrl/properties';
  static const String favorites = '$apiUrl/favorites';
  static const String leads = '$apiUrl/leads';
  static const String messages = '$apiUrl/messages';
  static const String plans = '$apiUrl/admin/plans';

  static const String cmiInit = '$apiUrl/checkout/cmi/init';
  static const String cmiCallback = '$apiUrl/checkout/cmi/callback';

  static const String patternSave = '$apiUrl/auth/pattern/save';
  static const String patternVerify = '$apiUrl/auth/pattern/verify';
  static const String patternCheck = '$apiUrl/auth/pattern/check';

  static const String webauthnRegisterBegin = '$apiUrl/auth/webauthn/register/begin';
  static const String webauthnRegisterComplete = '$apiUrl/auth/webauthn/register/complete';
  static const String webauthnLoginBegin = '$apiUrl/auth/webauthn/login/begin';
  static const String webauthnLoginComplete = '$apiUrl/auth/webauthn/login/complete';

  static const String agencyStats = '$apiUrl/agency/stats';
  static const String agencyTeam = '$apiUrl/agency/team';
}
