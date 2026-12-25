abstract final class ApiConfig {
  static final Uri baseUrl = Uri.parse('https://vot.co.tm/');
  static final Uri login = baseUrl.resolve('api/login');
  static final Uri patient = baseUrl.resolve('api/patient');
  static final Uri uploadVideo = baseUrl.resolve('api/add-new-video');

  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 10);
}
