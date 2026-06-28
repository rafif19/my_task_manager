// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() async {
  const apiKey = 'AIzaSyCdjoZQPqbnf-cA8FrsyADiTfNru9eCSC0';
  const projectId = 'my-task-manager-32f55';

  print('=== Firestore Seeding Script ===');
  stdout.write('Enter email to seed tasks for [default: test@example.com]: ');
  var emailInput = stdin.readLineSync()?.trim();
  final email = emailInput != null && emailInput.isNotEmpty ? emailInput : 'test@example.com';

  stdout.write('Enter password [default: password]: ');
  var passwordInput = stdin.readLineSync()?.trim();
  final password = passwordInput != null && passwordInput.isNotEmpty ? passwordInput : 'password';

  print('\nAuthenticating with Firebase Auth...');
  final httpClient = HttpClient();

  String? idToken;
  String? userId;

  try {
    // 1. Try to Login
    final signInUrl = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey');
    final signInRequest = await httpClient.postUrl(signInUrl);
    signInRequest.headers.set('content-type', 'application/json');
    signInRequest.add(utf8.encode(jsonEncode({
      'email': email,
      'password': password,
      'returnSecureToken': true,
    })));

    final signInResponse = await signInRequest.close();
    final signInBody = await signInResponse.transform(utf8.decoder).join();
    final signInData = jsonDecode(signInBody) as Map<String, dynamic>;

    if (signInResponse.statusCode == 200) {
      idToken = signInData['idToken'] as String?;
      userId = signInData['localId'] as String?;
      print('Logged in successfully! User ID: $userId');
    } else {
      // If user not found, try to Register
      final error = signInData['error']?['message'];
      if (error == 'EMAIL_NOT_FOUND' || error == 'INVALID_LOGIN_CREDENTIALS') {
        print('User not found. Registering new user...');
        final signUpUrl = Uri.parse(
            'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey');
        final signUpRequest = await httpClient.postUrl(signUpUrl);
        signUpRequest.headers.set('content-type', 'application/json');
        signUpRequest.add(utf8.encode(jsonEncode({
          'email': email,
          'password': password,
          'returnSecureToken': true,
        })));

        final signUpResponse = await signUpRequest.close();
        final signUpBody = await signUpResponse.transform(utf8.decoder).join();
        final signUpData = jsonDecode(signUpBody) as Map<String, dynamic>;

        if (signUpResponse.statusCode == 200) {
          idToken = signUpData['idToken'] as String?;
          userId = signUpData['localId'] as String?;
          print('Registered successfully! User ID: $userId');
        } else {
          print('Registration failed: ${signUpData['error']?['message']}');
          httpClient.close();
          return;
        }
      } else {
        print('Login failed: $error');
        httpClient.close();
        return;
      }
    }

    if (idToken == null || userId == null) {
      print('Authentication failed (missing tokens).');
      httpClient.close();
      return;
    }

    print('\nSeeding mock tasks into Firestore under `/users/$userId/tasks`...');

    final mockTasks = [
      {
        'title': 'Review Project Requirements',
        'description': 'Go through the DES3113 lab test rubrics to ensure all Firebase Authentication and Firestore features are fully covered.',
        'createdAt': DateTime.now().subtract(const Duration(hours: 3)).toUtc().toIso8601String(),
      },
      {
        'title': 'Design Database Schema',
        'description': 'Establish task subcollections under user documents to guarantee absolute data isolation between different authenticated users.',
        'createdAt': DateTime.now().subtract(const Duration(hours: 2)).toUtc().toIso8601String(),
      },
      {
        'title': 'Polishing User Interface',
        'description': 'Apply slate, indigo, and cyan colors along with custom Google Fonts to create a modern, premium aesthetic.',
        'createdAt': DateTime.now().subtract(const Duration(hours: 1)).toUtc().toIso8601String(),
      },
      {
        'title': 'Push Code to GitHub',
        'description': 'Commit all phase implementation files and push them to a public repository with clean history.',
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      },
    ];

    for (var i = 0; i < mockTasks.length; i++) {
      final task = mockTasks[i];
      final url = Uri.parse(
          'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/users/$userId/tasks');
      final request = await httpClient.postUrl(url);
      request.headers.set('content-type', 'application/json');
      request.headers.set('authorization', 'Bearer $idToken');

      request.add(utf8.encode(jsonEncode({
        'fields': {
          'title': {'stringValue': task['title']},
          'description': {'stringValue': task['description']},
          'createdAt': {'timestampValue': task['createdAt']},
        }
      })));

      final response = await request.close();
      if (response.statusCode == 200) {
        print('Inserted Task ${i + 1}/${mockTasks.length}: "${task['title']}"');
      } else {
        final body = await response.transform(utf8.decoder).join();
        print('Failed to insert task ${i + 1}: Status ${response.statusCode}, Response: $body');
      }
    }

    print('\nSeeding completed successfully!');
    print('You can now log in with the following credentials to view the tasks:');
    print('Email: $email');
    print('Password: $password');

  } catch (e) {
    print('An error occurred during seeding: $e');
  } finally {
    httpClient.close();
  }
}
