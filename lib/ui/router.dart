import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/entry/entry_edit_page.dart';
import 'package:dear_self/ui/entry/entry_preview_page.dart';
import 'package:dear_self/ui/entry/mood/mood_select_page.dart';
import 'package:dear_self/ui/home/home_page.dart';
import 'package:dear_self/ui/journals/journal_edit_page.dart';
import 'package:dear_self/ui/journals/journal_page.dart';
import 'package:dear_self/ui/stats/stats_page.dart';
import 'package:go_router/go_router.dart';

abstract final class Routes {
  static const home = '/';
  static const stats = '/stats';
  static const journals = '/journals';
  static const newJournal = '/journals/new';
  static String editJournal(String id) => '/journals/$id/edit';
  static const newEntry = '/entries/new';
  static String writeEntry(Mood mood) => '/entries/new/write?mood=${mood.name}';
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
          path: 'stats',
          builder: (_, _) {
            return StatsPage(service: service);
          },
        ),
        GoRoute(
          path: 'journals',
          builder: (_, _) {
            return JournalPage(service: service);
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'new',
              builder: (_, _) => JournalEditPage.create(service: service),
            ),
            GoRoute(
              path: ':journalId/edit',
              redirect: (_, state) =>
                  service.getJournalById(state.pathParameters['journalId']!) ==
                      null
                  ? Routes.journals
                  : null,
              builder: (_, state) => JournalEditPage.edit(
                service: service,
                journalId: state.pathParameters['journalId']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'entries/new',
          builder: (_, _) {
            return const MoodSelectPage();
          },
        ),
        GoRoute(
          path: '/entries/new/write',
          redirect: (_, state) =>
              _moodFrom(state) == null ? Routes.newEntry : null,
          builder: (_, state) =>
              EntryEditPage.create(service: service, mood: _moodFrom(state)!),
        ),
        GoRoute(
          path: 'entries/:entryId',
          redirect: (_, state) =>
              service.getEntryById(state.pathParameters['entryId']!) == null
              ? Routes.home
              : null,
          builder: (_, state) => EntryPreviewPage(
            service: service,
            entryId: state.pathParameters['entryId']!,
          ),
          routes: <RouteBase>[
            GoRoute(
              path: 'edit',
              builder: (_, state) => EntryEditPage.edit(
                service: service,
                entryId: state.pathParameters['entryId']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
