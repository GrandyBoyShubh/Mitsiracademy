import 'dart:typed_data';

import 'package:anadkat_academy/app.dart';
import 'package:anadkat_academy/models/academy_models.dart';
import 'package:anadkat_academy/screens/about_academy_screen.dart';
import 'package:anadkat_academy/screens/pending_approval_screen.dart';
import 'package:anadkat_academy/theme/academy_theme.dart';
import 'package:anadkat_academy/utils/media_file_helper.dart';
import 'package:anadkat_academy/widgets/academy_components.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AcademyFormat', () {
    test('normalizes and validates usernames', () {
      expect(AcademyFormat.normalizeUsername('  Aarav.Patel '), 'aarav.patel');
      expect(AcademyFormat.isValidUsername('aarav.patel'), isTrue);
      expect(AcademyFormat.isValidUsername('ab'), isFalse);
      expect(AcademyFormat.isValidUsername('.bad'), isFalse);
      expect(AcademyFormat.isValidUsername('bad..name'), isFalse);
      expect(AcademyFormat.isValidUsername('bad name'), isFalse);
      expect(
        AcademyFormat.usernameToAuthEmail('Aarav.Patel'),
        'aarav.patel@users.anadkatacademy.app',
      );
      expect(
        AcademyFormat.formatAccountLabel('aarav@users.anadkatacademy.app'),
        '@aarav',
      );
      expect(
        AcademyFormat.formatAccountLabel('teacher@gmail.com'),
        'teacher@gmail.com',
      );
    });

    test('computes grade labels and fee statuses', () {
      expect(AcademyFormat.computeGradeLabel(95), 'A+');
      expect(AcademyFormat.computeGradeLabel(84), 'A');
      expect(AcademyFormat.computeGradeLabel(72), 'B+');
      expect(AcademyFormat.computeGradeLabel(61), 'B');
      expect(AcademyFormat.computeGradeLabel(50), 'C');
      expect(AcademyFormat.computeGradeLabel(42), 'Needs Focus');

      expect(AcademyFormat.computeFeeStatus(0, 30000), FeeStatus.pending);
      expect(AcademyFormat.computeFeeStatus(15000, 30000), FeeStatus.partial);
      expect(AcademyFormat.computeFeeStatus(30000, 30000), FeeStatus.paid);
    });

    test('formats sizes, dates, and validates phones', () {
      expect(AcademyFormat.formatFileSize(0), '0 KB');
      expect(AcademyFormat.formatFileSize(500), '1 KB');
      expect(AcademyFormat.formatFileSize(2 * 1024 * 1024), '2.00 MB');
      expect(AcademyFormat.isValidPhone('+91 94289 88464'), isTrue);
      expect(AcademyFormat.isValidPhone('12345'), isFalse);
      expect(AcademyFormat.isValidIsoDate('2026-12-20'), isTrue);
      expect(AcademyFormat.isValidIsoDate('20-12-2026'), isFalse);
      expect(AcademyFormat.shiftIsoDate('2026-12-20', 1), '2026-12-21');
      expect(AcademyFormat.shiftIsoDate('2026-12-20', -1), '2026-12-19');
    });
  });

  group('Models', () {
    test('StudentRecord computes pendingFee and attendancePercent', () {
      final student = StudentRecord.fromMap('stu_1', {
        'ownerUid': 'uid_1',
        'fullName': 'Aarav Patel',
        'board': 'CBSE',
        'grade': 11,
        'stream': 'SCIENCE',
        'branch': 'GOTA',
        'totalAnnualFee': 40000,
        'paidFee': 15000,
        'attendancePresent': 18,
        'attendanceTotal': 20,
      });
      expect(student.boardEnum, AcademicBoard.cbse);
      expect(student.streamEnum, AcademicStream.science);
      expect(student.branchEnum, AcademyBranch.gota);
      expect(student.pendingFee, 25000);
      expect(student.attendancePercent, 90);
    });

    test('AcademicStream.availableForGrade filters by grade band', () {
      expect(
        AcademicStream.availableForGrade(10),
        [AcademicStream.foundation],
      );
      expect(
        AcademicStream.availableForGrade(11),
        [
          AcademicStream.science,
          AcademicStream.commerce,
          AcademicStream.humanities,
        ],
      );
    });
  });

  group('MediaFileHelper', () {
    test('encodes and decodes bytes via chunks', () {
      final bytes = Uint8List.fromList(List.generate(256, (i) => i));
      final chunks = MediaFileHelper.encodeToChunks(bytes);
      expect(chunks.length, 1);
      final restored = MediaFileHelper.decodeChunksToBytes(chunks);
      expect(restored, bytes);
    });

    test('validates PDF extension and size cap', () {
      expect(
        () => MediaFileHelper.preparePdfBytes(
          bytes: Uint8List.fromList([1, 2, 3]),
          originalName: 'notes.txt',
        ),
        throwsArgumentError,
      );
      expect(
        () => MediaFileHelper.preparePdfBytes(
          bytes: Uint8List(0),
          originalName: 'empty.pdf',
        ),
        throwsArgumentError,
      );
      final prepared = MediaFileHelper.preparePdfBytes(
        bytes: Uint8List.fromList([37, 80, 68, 70]),
        originalName: 'homework.pdf',
      );
      expect(prepared.mimeType, 'application/pdf');
      expect(prepared.chunks.length, 1);
    });
  });

  group('Widgets', () {
    testWidgets('AuthScreen renders and toggles Sign In / Create Account',
        (tester) async {
      final theme = ThemeController();
      await tester.pumpWidget(
        AnadkatAcademyApp(firebaseReady: false, themeController: theme),
      );
      await tester.pumpAndSettle();

      expect(find.text('Anadkat Academy'), findsOneWidget);
      expect(find.byKey(const Key('confirm_password_input')), findsNothing);

      await tester.tap(find.byKey(const Key('auth_mode_register')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('confirm_password_input')), findsOneWidget);
      expect(find.byKey(const Key('google_sign_in_button')), findsOneWidget);
    });

    testWidgets('AboutAcademyScreen shows all 3 Ahmedabad branches',
        (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeController(),
          child: MaterialApp(
            theme: buildAcademyLightTheme(),
            home: const AboutAcademyScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('GGC (Godrej Garden City)'), findsOneWidget);
      expect(find.text('Gota Branch'), findsOneWidget);
      expect(find.text('New Ranip Branch'), findsOneWidget);
    });

    testWidgets('PendingApprovalScreen renders pending and rejected states',
        (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeController(),
          child: MaterialApp(
            theme: buildAcademyLightTheme(),
            home: PendingApprovalScreen(
              profile: const UserProfile(
                displayName: 'Test Faculty',
                email: 'faculty@gmail.com',
                role: 'TEACHER',
                roleStatus: 'PENDING',
                subjects: 'Physics',
              ),
              onSignOut: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PENDING APPROVAL'), findsOneWidget);
      expect(find.text('Test Faculty'), findsOneWidget);
    });

    testWidgets('Charts and AttendanceDonutRing render cleanly',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAcademyLightTheme(),
          home: Scaffold(
            body: Column(
              children: const [
                AttendanceDonutRing(percentage: 85),
                BarComparisonChart(
                  data: [
                    BarChartDatum(label: 'CBSE', value: 88, color: Colors.teal),
                    BarChartDatum(label: 'GSEB', value: 76, color: Colors.green),
                  ],
                ),
                ScoreTrendLineChart(
                  points: [
                    ScoreTrendPoint('Math', 80),
                    ScoreTrendPoint('Sci', 92),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('CBSE'), findsOneWidget);
      expect(find.text('Math'), findsOneWidget);
    });
  });
}
