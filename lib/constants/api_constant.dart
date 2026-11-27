class ApiConstant {
  // Sesuaikan IP dengan komputer yang menjalankan Laravel
  static const String baseUrlLaravel = 'http://10.10.11.19:8000/api';
  static const String publicApiUrl =
      'https://pokeapi.co/api/v2/pokemon?limit=50';
  static const String spriteBaseUrl =
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon';

  static const String register = '$baseUrlLaravel/register';
  static const String login = '$baseUrlLaravel/login';
  static const String logout = '$baseUrlLaravel/logout';
  static const String user = '$baseUrlLaravel/user';
  static const String battleTeams = '$baseUrlLaravel/battle-teams';
  static const String myPokemons = '$baseUrlLaravel/my-pokemons';

  static String sprite(int number) => '$spriteBaseUrl/$number.png';
}
