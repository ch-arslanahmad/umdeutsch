import 'package:flutter/material.dart';
import 'package:umdeutsch/navigation/app_page_route.dart';
import 'package:umdeutsch/screens/lesson_screen.dart';
import 'package:umdeutsch/lesson/lesson_question.dart';

Route<LessonResult?> lessonRoute({
  required String lessonId,
  required VoidCallback onClose,
  required ValueChanged<LessonResult> onComplete,
  Future<void> Function()? onActivityQualified,
}) => AppPageRoute<LessonResult?>(
  builder: (_) => LessonScreen(
    lessonId: lessonId,
    onClose: onClose,
    onComplete: onComplete,
    onActivityQualified: onActivityQualified,
  ),
);
