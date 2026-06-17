/// Challenge card widget for displaying challenges in a list or grid.
/// Shows challenge details, progress, and action buttons.

import 'package:flutter/material.dart';

class ChallengeCard extends StatelessWidget {
  final String id;
  final String title;
  final String? description;
  final String? category;
  final double progress; // 0.0 to 1.0
  final int completed;
  final int total;
  final int longestStreak;
  final int currentStreak;
  final bool isCompleted;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onMarkComplete;
  final VoidCallback? onDelete;

  const ChallengeCard({
    Key? key,
    required this.id,
    required this.title,
    this.description,
    this.category,
    required this.progress,
    required this.completed,
    required this.total,
    required this.longestStreak,
    required this.currentStreak,
    this.isCompleted = false,
    this.isActive = true,
    required this.onTap,
    this.onMarkComplete,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isCompleted ? 0 : 2,
        color: isCompleted
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (category != null) ...[
                          const SizedBox(height: 4),
                          Chip(
                            label: Text(
                              category!,
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isCompleted)
                    Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                      size: 32,
                    ),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 8),
                Text(
                  description!,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted
                        ? Colors.green
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$completed/$total days',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: Colors.orange,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        currentStreak.toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              if (!isCompleted && isActive) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (onMarkComplete != null)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onMarkComplete,
                          child: const Text('Mark Complete'),
                        ),
                      ),
                    if (onMarkComplete != null && onDelete != null)
                      const SizedBox(width: 8),
                    if (onDelete != null)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: onDelete,
                          padding: EdgeInsets.zero,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
