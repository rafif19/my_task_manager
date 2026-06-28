import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class _TagInfo {
  final String label;
  final IconData icon;
  final Color primaryColor;
  final Color backgroundColor;

  _TagInfo({
    required this.label,
    required this.icon,
    required this.primaryColor,
    required this.backgroundColor,
  });
}

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
  });

  _TagInfo _getAutoTag() {
    final text = '${task.title} ${task.description}'.toLowerCase();

    if (text.contains('math') ||
        text.contains('study') ||
        text.contains('exam') ||
        text.contains('class') ||
        text.contains('learn') ||
        text.contains('course') ||
        text.contains('assignment') ||
        text.contains('homework') ||
        text.contains('read')) {
      return _TagInfo(
        label: 'Learning',
        icon: Icons.school_outlined,
        primaryColor: const Color(0xFF8B5CF6), // Violet 500
        backgroundColor: const Color(0xFFF5F3FF), // Violet 50
      );
    }

    if (text.contains('git') ||
        text.contains('code') ||
        text.contains('dev') ||
        text.contains('bug') ||
        text.contains('program') ||
        text.contains('deploy') ||
        text.contains('server') ||
        text.contains('firebase') ||
        text.contains('database') ||
        text.contains('flutter') ||
        text.contains('api')) {
      return _TagInfo(
        label: 'Dev & Tech',
        icon: Icons.code_rounded,
        primaryColor: const Color(0xFF0EA5E9), // Sky 500
        backgroundColor: const Color(0xFFF0F9FF), // Sky 50
      );
    }

    if (text.contains('buy') ||
        text.contains('shop') ||
        text.contains('groceries') ||
        text.contains('store') ||
        text.contains('purchase') ||
        text.contains('order') ||
        text.contains('market') ||
        text.contains('cart')) {
      return _TagInfo(
        label: 'Shopping',
        icon: Icons.shopping_cart_outlined,
        primaryColor: const Color(0xFFF59E0B), // Amber 500
        backgroundColor: const Color(0xFFFEF3C7), // Amber 50
      );
    }

    if (text.contains('workout') ||
        text.contains('gym') ||
        text.contains('health') ||
        text.contains('exercise') ||
        text.contains('run') ||
        text.contains('meditate') ||
        text.contains('fit')) {
      return _TagInfo(
        label: 'Health & Gym',
        icon: Icons.fitness_center_rounded,
        primaryColor: const Color(0xFF10B981), // Emerald 500
        backgroundColor: const Color(0xFFECFDF5), // Emerald 50
      );
    }

    return _TagInfo(
      label: 'General',
      icon: Icons.bookmark_outline_rounded,
      primaryColor: const Color(0xFF0D9488), // Teal 600
      backgroundColor: const Color(0xFFF0FDFA), // Teal 50
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('MMM d, yyyy • h:mm a');
    final String formattedDate = formatter.format(task.createdAt);
    final tagInfo = _getAutoTag();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Beautiful Gradient vertical bar reflecting tag color
              Container(
                width: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      tagInfo.primaryColor,
                      tagInfo.primaryColor.withValues(alpha: 0.6),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Auto-Tag chip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: tagInfo.backgroundColor,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    tagInfo.icon,
                                    size: 13,
                                    color: tagInfo.primaryColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    tagInfo.label,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: tagInfo.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Task Title
                            Text(
                              task.title,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A), // Slate 900
                              ),
                            ),
                            if (task.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                task.description,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF475569), // Slate 600
                                  height: 1.4,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            // Date and Time info
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: Color(0xFF64748B), // Slate 500
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formattedDate,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Action buttons in a subtle vertical/horizontal align
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF3B82F6), // Accent Blue
                              size: 20,
                            ),
                            onPressed: onEdit,
                            tooltip: 'Edit Task',
                            splashRadius: 20,
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFEF4444), // Action Red
                              size: 20,
                            ),
                            onPressed: onDelete,
                            tooltip: 'Delete Task',
                            splashRadius: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
