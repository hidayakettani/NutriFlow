import '../../../../kitchen/actions.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';

class HistoryPreviewPage extends StatelessWidget {
  const HistoryPreviewPage({super.key, required this.state});
  final NutriFlowState state;

  @override
  Widget build(BuildContext context) {
    final days = state.pastMenuDays;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.desktopMaxWidth,
        ),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          itemCount: days.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.historyTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final p in state.plans)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.bookmark_outline),
                          title: Text(p['title']),
                          subtitle: Text(
                            "${p['date']} · ${p['dishes'].length} recetas",
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => openCollection(context, state, p),
                        ),
                      ),
                    Text(
                      days.isEmpty
                          ? 'Todavía no hay menús de días anteriores.'
                          : AppStrings.historySubtitle,
                    ),
                  ],
                ),
              );
            }
            final day = days[index - 1];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(
                  Icons.calendar_today_outlined,
                  color: context.nfColors.terracotta,
                ),
                title: Text(
                  '${DateFormatter.formatFullDate(day)} · ${day.year}',
                ),
                subtitle: Text(state.menuTitles(day).join(' · ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  state.selectDate(day);
                  state.navigateTo(AppDestination.week);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
