// Widget test untuk halaman menu, autentikasi, proyek, dan pendidikan.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

Project _sampleProject({
  String id = 'p1',
  String title = 'Portofolio Mobile',
  String slug = 'portofolio-mobile',
  String role = 'Developer',
  String description = 'Aplikasi portofolio berbasis Flutter',
  List<String> techStacks = const ['Flutter', 'Django'],
}) {
  return Project(
    id: id,
    title: title,
    slug: slug,
    role: role,
    description: description,
    projectUrl: 'https://example.com/$id',
    techStackNames: techStacks,
  );
}

Education _sampleEducation({
  int id = 1,
  String title = 'S1 Sistem Informasi',
  String location = 'Depok',
  DateTime? startedAt,
  DateTime? endedAt,
}) {
  return Education(
    id: id,
    title: title,
    startedAt: startedAt ?? DateTime.utc(2022, 8, 1),
    endedAt: endedAt,
    educationLoc: location,
    isOngoing: endedAt == null,
  );
}

Map<String, dynamic> _projectToJson(Project project) {
  return {
    'id': project.id,
    ...project.toJson(),
    'thumbnail_url': project.thumbnailUrl,
    'tech_stack_names': project.techStackNames,
    'star_count': project.starCount,
    'is_starred': project.isStarred,
    'starred_by_names': project.starredByNames,
  };
}

Map<String, dynamic> _educationToJson(Education education) {
  return {
    'id': education.id,
    ...education.toJson(),
    'is_ongoing': education.isOngoing,
  };
}

ApiClient _buildApiClient({
  List<Project> projects = const [],
  List<Education> educations = const [],
  http.Response? Function(http.Request request)? onProjectPost,
  http.Response? Function(http.Request request)? onEducationPost,
}) {
  final projectStore = [...projects];
  final educationStore = [...educations];

  return ApiClient(
    client: MockClient((request) async {
      final path = request.url.path;

      if (request.method == 'GET' && path == '/api/v1/projects/') {
        return http.Response(
          jsonEncode(projectStore.map(_projectToJson).toList()),
          200,
          headers: _jsonHeaders,
        );
      }
      if (request.method == 'POST' && path == '/api/v1/projects/') {
        final custom = onProjectPost?.call(request);
        if (custom != null) {
          return custom;
        }
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = Project(
          id: 'generated-${projectStore.length + 1}',
          title: body['title'] as String,
          slug: body['slug'] as String,
          role: (body['role'] as String?) ?? '',
          description: body['description'] as String,
          thumbnail: (body['thumbnail'] as String?) ?? '',
          thumbnailUrl: (body['thumbnail'] as String?) ?? '',
          projectUrl: (body['project_url'] as String?) ?? '',
          isFeatured: (body['is_featured'] as bool?) ?? false,
          techStacks: ((body['tech_stacks'] as List<dynamic>?) ?? [])
              .cast<int>(),
        );
        projectStore.add(created);
        return http.Response(
          jsonEncode(_projectToJson(created)),
          201,
          headers: _jsonHeaders,
        );
      }
      if (request.method == 'GET' && path == '/api/v1/educations/') {
        return http.Response(
          jsonEncode(educationStore.map(_educationToJson).toList()),
          200,
          headers: _jsonHeaders,
        );
      }
      if (request.method == 'POST' && path == '/api/v1/educations/') {
        final custom = onEducationPost?.call(request);
        if (custom != null) {
          return custom;
        }
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = Education(
          id: educationStore.length + 1,
          title: body['title'] as String,
          startedAt: DateTime.parse(body['started_at'] as String),
          endedAt: body['ended_at'] == null
              ? null
              : DateTime.parse(body['ended_at'] as String),
          educationLoc: body['education_loc'] as String,
          isOngoing: body['ended_at'] == null,
        );
        educationStore.add(created);
        return http.Response(
          jsonEncode(_educationToJson(created)),
          201,
          headers: _jsonHeaders,
        );
      }
      if (request.method == 'POST' && path == '/api/v1/auth/token/') {
        return http.Response(
          jsonEncode({'token': 'test-token'}),
          200,
          headers: _jsonHeaders,
        );
      }
      if (request.method == 'POST' && path == '/api/v1/auth/logout/') {
        return http.Response('', 204);
      }
      return http.Response('Not found', 404);
    }),
  );
}

Future<void> _pumpApp(
  WidgetTester tester, {
  ApiClient? apiClient,
  String? token,
}) async {
  final client = apiClient ?? _buildApiClient();
  await tester.pumpWidget(
    MyApp(
      apiClient: client,
      authState: AuthState(client, initialToken: token),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pickDefaultDate(WidgetTester tester, Finder field) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> _tapHomeItem(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openProjectForm(WidgetTester tester) async {
  await _tapHomeItem(tester, 'Tambah Proyek');
}

Future<void> _fillProjectForm(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'Portofolio Mobile');
  await tester.enterText(fields.at(1), 'portofolio-mobile');
  await tester.enterText(fields.at(2), 'Developer');
  await tester.enterText(fields.at(3), 'Aplikasi portofolio berbasis Flutter');
  await tester.enterText(fields.at(4), '');
  await tester.enterText(fields.at(5), 'https://example.com');
  await tester.pumpAndSettle();
}

Future<void> _tapSaveProject(WidgetTester tester) async {
  final saveButton = find.widgetWithText(ElevatedButton, 'Save');
  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();
  await tester.tap(saveButton);
  await tester.pumpAndSettle();
}

Future<void> _openEducationForm(WidgetTester tester) async {
  await _tapHomeItem(tester, 'Tambah Pendidikan');
}

Future<void> _fillEducationForm(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'S1 Sistem Informasi');
  await tester.enterText(fields.at(1), 'Depok');
  await _pickDefaultDate(tester, fields.at(2));
  await _pickDefaultDate(tester, fields.at(3));
  await tester.pumpAndSettle();
}

Future<void> _tapSaveEducation(WidgetTester tester) async {
  final saveButton = find.widgetWithText(ElevatedButton, 'Save');
  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();
  await tester.tap(saveButton);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan informasi profil dan tombol aksi', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('NPM'), findsOneWidget);
    expect(find.text('2506624461'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Wien Muhammad Hafizhurrohman'), findsOneWidget);
    expect(find.text('Class'), findsOneWidget);
    expect(find.text('PBP E'), findsOneWidget);

    expect(find.text('Lihat Proyek'), findsOneWidget);
    expect(find.text('Lihat Pendidikan'), findsOneWidget);
    expect(find.text('Tambah Proyek'), findsOneWidget);
    expect(find.text('Tambah Pendidikan'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Logout'), findsNothing);
  });

  testWidgets('menampilkan daftar proyek dari API', (
    WidgetTester tester,
  ) async {
    final api = _buildApiClient(
      projects: [
        _sampleProject(id: 'p1', title: 'Portofolio Mobile'),
        _sampleProject(id: 'p2', title: 'Web Portofolio', slug: 'web'),
      ],
    );
    await _pumpApp(tester, apiClient: api);

    await _tapHomeItem(tester, 'Lihat Proyek');

    expect(find.text('Achievements: Projects'), findsOneWidget);
    expect(find.text('Portofolio Mobile'), findsOneWidget);
    expect(find.text('Web Portofolio'), findsOneWidget);
    expect(find.text('Flutter, Django'), findsNWidgets(2));
  });

  testWidgets('menampilkan pesan kosong saat tidak ada proyek', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await _tapHomeItem(tester, 'Lihat Proyek');

    expect(find.text('No projects found.'), findsOneWidget);
  });

  testWidgets('membuka detail proyek dengan seluruh field', (
    WidgetTester tester,
  ) async {
    final api = _buildApiClient(projects: [_sampleProject()]);
    await _pumpApp(tester, apiClient: api);

    await _tapHomeItem(tester, 'Lihat Proyek');
    await tester.tap(find.text('Portofolio Mobile'));
    await tester.pumpAndSettle();

    expect(find.text('Slug'), findsOneWidget);
    expect(find.text('portofolio-mobile'), findsOneWidget);
    expect(find.text('Developer'), findsWidgets);
    expect(find.text('Project URL'), findsOneWidget);
    expect(find.text('Tech Stack'), findsOneWidget);
    expect(find.text('Flutter, Django'), findsOneWidget);
    expect(find.text('Stars'), findsOneWidget);
  });

  testWidgets('Tambah Proyek saat belum login membuka halaman Login', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await _openProjectForm(tester);

    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });

  testWidgets('login berhasil membuka form proyek', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await _openProjectForm(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Add Project Form'), findsOneWidget);
  });

  testWidgets('form proyek kosong menampilkan pesan validasi', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, token: 'test-token');
    await _openProjectForm(tester);

    await _tapSaveProject(tester);

    expect(find.text('Judul proyek tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Slug tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Deskripsi proyek tidak boleh kosong!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('slug otomatis mengikuti judul proyek', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, token: 'test-token');
    await _openProjectForm(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Portofolio Mobile',
    );
    await tester.pumpAndSettle();

    expect(find.text('portofolio-mobile'), findsOneWidget);
  });

  testWidgets('form proyek valid mengirim POST dengan token dan ke daftar', (
    WidgetTester tester,
  ) async {
    String? authHeader;
    final api = _buildApiClient(
      onProjectPost: (request) {
        authHeader = request.headers['Authorization'];
        return null;
      },
    );
    await _pumpApp(tester, apiClient: api, token: 'test-token');
    await _openProjectForm(tester);
    await _fillProjectForm(tester);

    await _tapSaveProject(tester);

    expect(authHeader, 'Token test-token');
    expect(find.text('Proyek berhasil ditambahkan!'), findsOneWidget);
    expect(find.text('Judul: Portofolio Mobile'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Lihat Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Achievements: Projects'), findsOneWidget);
    expect(find.text('Portofolio Mobile'), findsOneWidget);
  });

  testWidgets('POST proyek 401 mengakhiri sesi dan meminta login ulang', (
    WidgetTester tester,
  ) async {
    final api = _buildApiClient(
      onProjectPost: (request) => http.Response('Unauthorized', 401),
    );
    await _pumpApp(tester, apiClient: api, token: 'expired-token');
    await _openProjectForm(tester);
    await _fillProjectForm(tester);

    await _tapSaveProject(tester);

    expect(find.text('Sesi berakhir. Silakan login kembali.'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });

  testWidgets('menampilkan daftar pendidikan dari API', (
    WidgetTester tester,
  ) async {
    final api = _buildApiClient(
      educations: [
        _sampleEducation(id: 1, title: 'S1 Sistem Informasi'),
        _sampleEducation(
          id: 2,
          title: 'SMA Negeri 1',
          location: 'Bandung',
          endedAt: DateTime.utc(2022, 6, 1),
        ),
      ],
    );
    await _pumpApp(tester, apiClient: api);

    await _tapHomeItem(tester, 'Lihat Pendidikan');

    expect(find.text('Achievements: Education'), findsOneWidget);
    expect(find.text('S1 Sistem Informasi'), findsOneWidget);
    expect(find.text('SMA Negeri 1'), findsOneWidget);
    expect(find.text('Ongoing'), findsOneWidget);
  });

  testWidgets('menampilkan pesan kosong saat tidak ada pendidikan', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await _tapHomeItem(tester, 'Lihat Pendidikan');

    expect(find.text('No education found.'), findsOneWidget);
  });

  testWidgets('membuka detail pendidikan dengan seluruh field', (
    WidgetTester tester,
  ) async {
    final api = _buildApiClient(educations: [_sampleEducation()]);
    await _pumpApp(tester, apiClient: api);

    await _tapHomeItem(tester, 'Lihat Pendidikan');
    await tester.tap(find.text('S1 Sistem Informasi'));
    await tester.pumpAndSettle();

    expect(find.text('Lokasi'), findsOneWidget);
    expect(find.text('Depok'), findsWidgets);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('Masih berlangsung'), findsOneWidget);
  });

  testWidgets('Tambah Pendidikan saat belum login membuka halaman Login', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await _openEducationForm(tester);

    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });

  testWidgets('login berhasil membuka form pendidikan', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await _openEducationForm(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Add Education Form'), findsOneWidget);
  });

  testWidgets('form pendidikan kosong menampilkan pesan validasi', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, token: 'test-token');
    await _openEducationForm(tester);

    await _tapSaveEducation(tester);

    expect(find.text('Judul pendidikan tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Lokasi pendidikan tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Tanggal mulai wajib diisi!'), findsOneWidget);
    expect(find.text('Tanggal selesai wajib diisi!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('form pendidikan valid mengirim POST dan ke daftar', (
    WidgetTester tester,
  ) async {
    String? authHeader;
    Map<String, dynamic>? body;
    final api = _buildApiClient(
      onEducationPost: (request) {
        authHeader = request.headers['Authorization'];
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return null;
      },
    );
    await _pumpApp(tester, apiClient: api, token: 'test-token');
    await _openEducationForm(tester);
    await _fillEducationForm(tester);

    await _tapSaveEducation(tester);

    expect(authHeader, 'Token test-token');
    expect(body?['title'], 'S1 Sistem Informasi');
    expect(body?['education_loc'], 'Depok');
    expect(body?.containsKey('started_at'), isTrue);
    expect(find.text('Pendidikan berhasil ditambahkan!'), findsOneWidget);
    expect(find.text('Judul: S1 Sistem Informasi'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Lihat Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Achievements: Education'), findsOneWidget);
    expect(find.text('S1 Sistem Informasi'), findsOneWidget);
  });

  testWidgets('pendidikan ongoing mengirim ended_at null', (
    WidgetTester tester,
  ) async {
    Map<String, dynamic>? body;
    final api = _buildApiClient(
      onEducationPost: (request) {
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return null;
      },
    );
    await _pumpApp(tester, apiClient: api, token: 'test-token');
    await _openEducationForm(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'S2 Ilmu Komputer');
    await tester.enterText(fields.at(1), 'Jakarta');
    await _pickDefaultDate(tester, fields.at(2));

    final ongoingSwitch = find.widgetWithText(
      SwitchListTile,
      'Masih berlangsung',
    );
    await tester.ensureVisible(ongoingSwitch);
    await tester.pumpAndSettle();
    await tester.tap(ongoingSwitch);
    await tester.pumpAndSettle();

    await _tapSaveEducation(tester);

    expect(body?['ended_at'], isNull);
    expect(find.text('Pendidikan berhasil ditambahkan!'), findsOneWidget);
  });

  testWidgets('POST pendidikan 401 mengakhiri sesi dan meminta login ulang', (
    WidgetTester tester,
  ) async {
    final api = _buildApiClient(
      onEducationPost: (request) => http.Response('Unauthorized', 401),
    );
    await _pumpApp(tester, apiClient: api, token: 'expired-token');
    await _openEducationForm(tester);
    await _fillEducationForm(tester);

    await _tapSaveEducation(tester);

    expect(find.text('Sesi berakhir. Silakan login kembali.'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });
}
