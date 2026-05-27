class ApiConfig {
  // Cambia esta IP por la de tu máquina en la red local
  // Para encontrarla ejecuta: ip addr show | grep "inet " 
  // Ejemplo: 192.168.1.XX
  // NO uses localhost ni 127.0.0.1 — el celular no puede alcanzar tu PC así
  static const String baseUrl = 'https://jardineros-api-latest.onrender.com';

  // Endpoints
  static const String register = '$baseUrl/api/auth/register';
  static const String login = '$baseUrl/api/auth/login';
  static const String logbooks = '$baseUrl/api/logbooks';
  static const String users = '$baseUrl/api/users';
}
