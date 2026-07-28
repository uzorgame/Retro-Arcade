import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/core/constants/app_strings.dart';
import 'package:retro_arcade_collection/injection/injection_container.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/repositories/leaderboard_repository.dart';
import 'package:retro_arcade_collection/features/leaderboard/presentation/bloc/leaderboard_bloc.dart';
import 'package:retro_arcade_collection/features/leaderboard/presentation/bloc/leaderboard_event.dart';
import 'package:retro_arcade_collection/features/leaderboard/presentation/bloc/leaderboard_state.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LeaderboardBloc(
        repository: getIt<LeaderboardRepository>(),
      )..add(const LoadLeaderboardEvent()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(AppStrings.leaderboard),
        ),
        body: SafeArea(
          child: BlocBuilder<LeaderboardBloc, LeaderboardState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (state.errorMessage != null && state.scores.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppDimensions.spacingM),
                      const Text(
                        'Offline mode',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppDimensions.fontSizeL,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingS),
                      Text(
                        state.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingM),
                      ElevatedButton(
                        onPressed: () {
                          context.read<LeaderboardBloc>().add(
                                const LoadLeaderboardEvent(),
                              );
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (state.scores.isEmpty) {
                return const Center(
                  child: Text(
                    'No scores yet',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<LeaderboardBloc>().add(
                        const LoadLeaderboardEvent(),
                      );
                },
                child: ListView.builder(
                  itemCount: state.scores.length,
                  padding: const EdgeInsets.all(AppDimensions.spacingM),
                  itemBuilder: (context, index) {
                    final score = state.scores[index];
                    return Card(
                      color: AppColors.boardBackground,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          score.playerName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${score.timestamp.day}/${score.timestamp.month}/${score.timestamp.year}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: Text(
                          score.score.toString(),
                          style: const TextStyle(
                            color: AppColors.textAccent,
                            fontSize: AppDimensions.fontSizeL,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

