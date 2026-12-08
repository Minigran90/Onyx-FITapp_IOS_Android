import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/app_repository.dart';
import '../../theme/app_colors.dart';
import '../components/gradient_scaffold.dart';
import '../components/main_scaffold_with_tabs.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.contentOnly = false});

  final bool contentOnly;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _month = DateTime(n.year, n.month);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AppRepository>();
    final dates = repo.workoutDates;
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday; // 1=Mon

    final body = Column(
      children: [
        const ScreenHeader(title: 'History'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            children: [
              Row(
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text('${repo.totalWorkouts}',
                            style: const TextStyle(
                                color: AppColors.yellow,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        const Text('Workouts',
                            style:
                                TextStyle(color: AppColors.gray, fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${repo.totalVolumeAll.toStringAsFixed(0)} ${repo.weightUnit}',
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          const Text('Total volume',
                              style: TextStyle(
                                  color: AppColors.gray, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SurfaceCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() {
                            _month = DateTime(_month.year, _month.month - 1);
                          }),
                          icon: const Icon(Icons.chevron_left,
                              color: AppColors.white),
                        ),
                        Expanded(
                          child: Text(
                            DateFormat.yMMMM().format(_month),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _month = DateTime(_month.year, _month.month + 1);
                          }),
                          icon: const Icon(Icons.chevron_right,
                              color: AppColors.white),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                          SizedBox(
                            width: 32,
                            child: Text(d,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: AppColors.gray, fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                      ),
                      itemCount: firstWeekday - 1 + daysInMonth,
                      itemBuilder: (context, index) {
                        if (index < firstWeekday - 1) {
                          return const SizedBox.shrink();
                        }
                        final day = index - (firstWeekday - 1) + 1;
                        final date = DateTime(_month.year, _month.month, day);
                        final has = dates.any((d) =>
                            d.year == date.year &&
                            d.month == date.month &&
                            d.day == date.day);
                        final key =
                            DateFormat('yyyy-MM-dd').format(date);
                        return InkWell(
                          onTap: has
                              ? () =>
                                  context.push('/workout_history_stats/$key')
                              : null,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: has ? AppColors.yellow : Colors.transparent,
                            ),
                            child: Text(
                              '$day',
                              style: TextStyle(
                                color: has ? AppColors.black : AppColors.white,
                                fontWeight:
                                    has ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Recent',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...repo.history.reversed.take(10).map(
                    (h) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SurfaceCard(
                        onTap: () => context.push(
                            '/workout_history_stats/${h.date}/${h.workoutId}'),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.workoutName,
                                      style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w600)),
                                  Text(h.date,
                                      style: const TextStyle(
                                          color: AppColors.gray, fontSize: 12)),
                                ],
                              ),
                            ),
                            Text(
                              '${h.totalVolume.toStringAsFixed(0)} ${repo.weightUnit}',
                              style: const TextStyle(color: AppColors.yellow),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );

    if (widget.contentOnly) return body;
    return GradientScaffold(body: body);
  }
}
