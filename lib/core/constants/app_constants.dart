class AppConstants {
  // ✅ Replace with your Firebase Realtime Database URL
  static const String firebaseDatabaseUrl =
      'https://to-do-list-fbdf9-default-rtdb.firebaseio.com';

  // API endpoints
  static String tasksEndpoint(String uid) =>
      '$firebaseDatabaseUrl/users/$uid/tasks.json';

  static String taskEndpoint(String uid, String taskId) =>
      '$firebaseDatabaseUrl/users/$uid/tasks/$taskId.json';

  // App strings
  static const String appName = 'TodoFlow';
  static const String loginTitle = 'Welcome Back';
  static const String signupTitle = 'Create Account';
  static const String taskHint = 'What do you need to do?';

  // Priority labels
  static const List<String> priorities = ['Low', 'Medium', 'High'];
}
