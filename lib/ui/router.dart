import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/entry/entry_edit_page.dart';
import 'package:dear_self/ui/entry/entry_preview_page.dart';
import 'package:dear_self/ui/entry/mood_select_page.dart';
import 'package:dear_self/ui/home/home_page.dart';
import 'package:go_router/go_router.dart';

abstract final class Routes {
  static const home = '/';
  static const newEntry = '/entries/new';
  static const selectMood = '/entires/new/mood';
  static String writeEntry(Mood mood) =>
      '/entires/new/write?mood?=${mood.name}';
  static String entry(String id) => '/entries/$id';
  static String editEntry(String id) => '/entries/$id/edit';
}

Mood? _moodFrom(GoRouterState state) =>
    Mood.values.asNameMap()[state.uri.queryParameters['mood']];

GoRouter createRouter(JournalingService service) => GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (_, _) {
        return HomePage(service: service);
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/entries/new',
          builder: (_, _) {
            return const MoodSelectPage();
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'write',
              redirect: (_, state) =>
                  _moodFrom(state) == null ? Routes.newEntry : null,
              builder: (_, state) =>
                  EntryEditPage.create(mood: _moodFrom(state)!),
            ),
          ],
        ),
        GoRoute(
          path: 'entries/:entryId',
          builder: (_, state) =>
              EntryPreviewPage(entryId: state.pathParameters['entryId']!),
          routes: <RouteBase>[
            GoRoute(
              path: 'edit',
              builder: (_, state) =>
                  EntryEditPage.edit(entryId: state.pathParameters['entryId']!),
            ),
          ],
        ),
      ],
    ),
  ],
);
