// import 'package:flutter_test/flutter_test.dart';
// import 'package:http/http.dart' as http;
// import 'package:kiit_quest/models.dart';
// import 'package:kiit_quest/services/api_service.dart';
// import 'package:mockito/annotations.dart';
// import 'package:mockito/mockito.dart';

// import 'api_service_test.mocks.dart';

// @GenerateMocks([http.Client])
// void main() {
//   group('ApiService', () {
//     late ApiService apiService;
//     late MockClient client;
//     setUp(() {
//       client = MockClient();
//       apiService = ApiService(client: client);
//     });

//     group('fetchSubjects', () {
//       test('returns a list of subjects if the http call completes successfully', () async {
//         when(client.get(Uri.parse('https://my-json-server.typicode.com/your-username/your-repo/subjects')))
//             .thenAnswer((_) async => http.Response('[{"id":"CS2001","name":"Data Structures"}]', 200));

//         expect(await apiService.fetchSubjects(school: 'SOE', branch: 'CSE', semester: '4'), isA<List<Subject>>());
//       });

//       test('throws an exception if the http call completes with an error', () {
//         when(client.get(Uri.parse('https://my-json-server.typicode.com/your-username/your-repo/subjects')))
//             .thenAnswer((_) async => http.Response('Not Found', 404));

//         expect(apiService.fetchSubjects(school: 'SOE', branch: 'CSE', semester: '4'), throwsException);
//       });
//     });

//     group('fetchYears', () {
//       test('returns a list of years if the http call completes successfully', () async {
//         when(client.get(Uri.parse('https://my-json-server.typicode.com/your-username/your-repo/years?subjectId=CS2001')))
//             .thenAnswer((_) async => http.Response('[{"year":"2024","semester":"Even"}]', 200));

//         expect(await apiService.fetchYears(subjectId: 'CS2001'), isA<List<Year>>());
//       });

//       test('throws an exception if the http call completes with an error', () {
//         when(client.get(Uri.parse('https://my-json-server.typicode.com/your-username/your-repo/years?subjectId=CS2001')))
//             .thenAnswer((_) async => http.Response('Not Found', 404));

//         expect(apiService.fetchYears(subjectId: 'CS2001'), throwsException);
//       });
//     });

//     group('fetchPyq', () {
//       test('returns a pyq if the http call completes successfully', () async {
//         when(client.get(Uri.parse('https://my-json-server.typicode.com/your-username/your-repo/pyqs?subjectId=CS2001&year=2024')))
//             .thenAnswer((_) async => http.Response('{"id":"pyq1","subjectId":"CS2001","year":"2024","semester":"Even","url":"https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf"}', 200));

//         expect(await apiService.fetchPyq(subjectId: 'CS2001', year: '2024'), isA<Pyq>());
//       });

//       test('throws an exception if the http call completes with an error', () {
//         when(client.get(Uri.parse('https://my-json-server.typicode.com/your-username/your-repo/pyqs?subjectId=CS2001&year=2024')))
//             .thenAnswer((_) async => http.Response('Not Found', 404));

//         expect(apiService.fetchPyq(subjectId: 'CS2001', year: '2024'), throwsException);
//       });
//     });
//   });
// }
