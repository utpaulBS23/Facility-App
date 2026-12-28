import 'package:facility_management_app/src/core/utils/api_date.dart';
import 'package:facility_management_app/src/data/models/task_model.dart';

import '../../../../data/extension/date_time_parser.dart';
import '../../../../domain/entities/issue_iteration_entity.dart';
import '../../../../domain/entities/task_entity.dart';

extension TaskHistory on TaskEntity {
  List<IssueIterationEntity> toHistory() {
    final iterations = <IssueIterationEntity>[];

    // Add creation
    if (createdDate != null) {
      iterations.add(
        IssueIterationEntity(
          timestamp: createdDate!,
          action: 'created',
        ),
      );
    }

    // Parse history[] from API (comes as IssueHistoryModel objects)
    if (history != null && history is List) {
      final historyList = history as List;
      print('Parsing ${historyList.length} history items');
      for (var idx = 0; idx < historyList.length; idx++) {
        final item = historyList[idx];
        try {
          print('  Item[$idx]: type=${item.runtimeType}');

          // Convert to Map - handle both Map and typed model objects
          Map<String, dynamic>? itemMap;
          if (item is Map<String, dynamic>) {
            itemMap = item;
          } else if (item is Map) {
            itemMap = Map<String, dynamic>.from(item);
          } else {
            // Try to convert IssueHistoryModel to map by accessing fields dynamically
            final itemDyn = item as dynamic;
            itemMap = {
              'round': itemDyn.round,
              'completed_at': itemDyn.completedAt,
              'completed_by': itemDyn.completedBy,
              'photos': itemDyn.photos,
              'reopen': itemDyn.reopen,
            };
          }

          if (itemMap == null) {
            print('  - Failed to convert item to map');
            continue;
          }

          final completedAt = itemMap['completed_at'] as String?;
          final completedByDyn = itemMap['completed_by'] as dynamic;
          final photos = itemMap['photos'] as List?;
          final reopen = itemMap['reopen'];

          print('  - completed_at: $completedAt, photos: ${photos?.length ?? 0}, has_reopen: ${reopen != null}');

          // Add completion
          if (completedAt != null) {
            try {
              final timestamp = parseLocalIso(completedAt);
              if (timestamp != null) {
                final userName = (completedByDyn as dynamic)?.name as String? ?? (completedByDyn as Map)?['name'] as String?;

                if (photos != null && photos.isNotEmpty) {
                  try {
                    final photoDyn = photos.first as dynamic;
                    // Handle PhotoModel typed objects or Map
                    final photoUrl = (photoDyn as dynamic)?.url as String? ?? (photoDyn as Map)?['url'] as String?;
                    final photoAlt = (photoDyn as dynamic)?.alt as String? ?? (photoDyn as Map)?['alt'] as String?;

                    iterations.add(
                      IssueIterationEntity(
                        timestamp: timestamp,
                        action: 'completed',
                        user: userName,
                        photoUrl: photoUrl,
                        photoAlt: photoAlt,
                      ),
                    );
                    print('  - Added completion with photo at $completedAt');
                  } catch (photoErr) {
                    print('  - Photo access error ($photoErr), adding without photo');
                    iterations.add(
                      IssueIterationEntity(
                        timestamp: timestamp,
                        action: 'completed',
                        user: userName,
                      ),
                    );
                  }
                } else {
                  iterations.add(
                    IssueIterationEntity(
                      timestamp: timestamp,
                      action: 'completed',
                      user: userName,
                    ),
                  );
                  print('  - Added completion event at $completedAt');
                }
              }
            } catch (e) {
              print('  - Error parsing completion: $e');
            }
          }

          // Add reopen if present
          print('  - Checking reopen: ${reopen != null ? "EXISTS (type: ${reopen.runtimeType})" : "NULL"}');
          if (reopen != null) {
            print('  - ENTERING REOPEN BLOCK');
            try {
              print('  - Starting reopen conversion...');
              // Convert reopen to Map (may be typed IssueHistoryReopenModel)
              Map<String, dynamic> reopenMap;
              if (reopen is Map<String, dynamic>) {
                print('    - Branch: Map<String, dynamic>');
                reopenMap = reopen;
              } else if (reopen is Map) {
                print('    - Branch: Map (non-typed)');
                reopenMap = Map<String, dynamic>.from(reopen);
              } else {
                print('    - Branch: Typed object (IssueHistoryReopenModel)');
                // Try to extract fields dynamically
                final reopenDyn = reopen as dynamic;
                print('    - Accessing fields: reopenedAt=${reopenDyn.reopenedAt}');
                reopenMap = {
                  'reopened_at': reopenDyn.reopenedAt,
                  'reopened_by': reopenDyn.reopenedBy,
                  'reason': reopenDyn.reason,
                  'photo': reopenDyn.photo,
                };
                print('    - Map created successfully');
              }
              print('  - Reopen conversion complete, extracting values...');

              final reopenedAt = reopenMap['reopened_at'] as String?;
              final reason = reopenMap['reason'] as String?;
              final photo = reopenMap['photo'];
              // reopened_by is PersonModel typed object, not Map - access as dynamic
              final reopenedByDyn = reopenMap['reopened_by'] as dynamic;

              print('  - Reopen converted to map, photo type: ${photo.runtimeType}');

              print('  - Reopen data: reopened_at=$reopenedAt, reason=$reason, has_photo=${photo != null}');

              if (reopenedAt != null) {
                try {
                  final timestamp = parseLocalIso(reopenedAt);
                  if (timestamp != null) {
                    final userName = (reopenedByDyn as dynamic)?.name as String? ?? (reopenedByDyn as Map)?['name'] as String?;
                    // photo might be typed object or Map
                    final photoUrl = (photo as dynamic)?.url as String? ?? (photo as Map)?['url'] as String?;
                    final photoAlt = (photo as dynamic)?.alt as String? ?? (photo as Map)?['alt'] as String?;

                    print('  - Photo access: url=$photoUrl, alt=$photoAlt');

                    iterations.add(
                      IssueIterationEntity(
                        timestamp: timestamp,
                        action: 'reopened',
                        user: userName,
                        reason: reason,
                        photoUrl: photoUrl,
                        photoAlt: photoAlt,
                      ),
                    );
                    print('  - Added reopen event at $reopenedAt with photo');
                  }
                } catch (photoErr) {
                  print('  - Error accessing photo in reopen: $photoErr');
                  // Add without photo
                  final timestamp = parseLocalIso(reopenedAt);
                  if (timestamp != null) {
                    final userName = (reopenedByDyn as dynamic)?.name as String? ?? (reopenedByDyn as Map)?['name'] as String?;
                    iterations.add(
                      IssueIterationEntity(
                        timestamp: timestamp,
                        action: 'reopened',
                        user: userName,
                        reason: reason,
                      ),
                    );
                    print('  - Added reopen event at $reopenedAt without photo');
                  }
                }
              }
            } catch (e) {
              print('  - ERROR PARSING REOPEN: $e');
              print('  - Stack: ${StackTrace.current}');
            }
          }
        } catch (e) {
          print('  Item[$idx] parse error: $e');
          continue;
        }
      }
    } else {
      print('No history found (history: $history)');
    }


    // Sort descending (latest first) - all items
    iterations.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    print('=== HISTORY TIMELINE BEFORE LIVE ROUND ===');
    print('Total events before live round: ${iterations.length}');
    for (var i = 0; i < iterations.length; i++) {
      print('[$i] ${iterations[i].action} @ ${iterations[i].timestamp} | user=${iterations[i].user} | reason=${iterations[i].reason} | photo=${iterations[i].photoUrl != null ? 'YES' : 'NO'}');
    }
    print('=== HISTORY EVENTS SUMMARY ===');
    print('Created: ${iterations.where((e) => e.action == 'created').length}');
    print('Completed: ${iterations.where((e) => e.action == 'completed').length}');
    print('Reopened: ${iterations.where((e) => e.action == 'reopened').length}');
    print('Started: ${iterations.where((e) => e.action == 'started').length}');
    print('Open: ${iterations.where((e) => e.action == 'open').length}');

    // Add "live" round if issue is still open/in-progress (not fully resolved)
    // Live round = current state before next completion
    if (history != null && history is List) {
      final historyList = history as List;
      // Check if last round is not completed or still has an open reopen
      bool isStillOpen = false;

      if (historyList.isNotEmpty) {
        try {
          final lastItemDyn = historyList.last as dynamic;
          print('  - Last item type: ${lastItemDyn.runtimeType}');
          // Convert to Map like main parsing does
          Map<String, dynamic>? lastItemMap;
          if (lastItemDyn is Map) {
            print('    - Already a Map');
            lastItemMap = lastItemDyn as Map<String, dynamic>;
          } else {
            print('    - Typed object, extracting fields');
            try {
              final reopenVal = (lastItemDyn as dynamic).reopen;
              print('    - Extracted reopen: $reopenVal');
              lastItemMap = {
                'reopen': reopenVal,
              };
            } catch (fieldErr) {
              print('    - Error extracting reopen field: $fieldErr');
            }
          }

          if (lastItemMap != null) {
            final reopen = lastItemMap['reopen'];
            print('  - Reopen value: $reopen, type: ${reopen.runtimeType}');
            isStillOpen = reopen != null;
          }
          print('  - Reopen check result: isStillOpen=$isStillOpen');
        } catch (e) {
          print('  - Reopen check error: $e');
        }
      }

      // If issue status is not "resolved" and we have history, it's the live round
      print('  - Live round check: isStillOpen=$isStillOpen, historyEmpty=${historyList.isEmpty}, status=$status, resolved=${status != TaskStatus.resolved}');
      if (isStillOpen || (historyList.isEmpty && status != TaskStatus.resolved)) {
        iterations.add(
          IssueIterationEntity(
            timestamp: resolvedDate ?? DateTime.now(),
            action: status == TaskStatus.inProgress ? 'started' : 'open',
            user: null,
          ),
        );
        print('Added live round: status=$status, action=${status == TaskStatus.inProgress ? "started" : "open"}');
        iterations.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Descending (latest first)
      } else {
        print('  - Live round NOT added: condition=false');
      }
    }

    print('=== FINAL HISTORY TIMELINE ===');
    print('Total iterations: ${iterations.length}');
    for (var i = 0; i < iterations.length; i++) {
      print('[$i] ${iterations[i].action} @ ${iterations[i].timestamp} | user=${iterations[i].user} | reason=${iterations[i].reason} | photo=${iterations[i].photoUrl != null ? 'YES' : 'NO'}');
    }
    print('=== END HISTORY ===');

    return iterations;
  }
}
