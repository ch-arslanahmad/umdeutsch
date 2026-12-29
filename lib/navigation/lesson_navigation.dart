import 'package:umdeutsch/lesson/lesson_repository.dart';
import 'package:flutter/material.dart';
import 'package:umdeutsch/navigation/app_page_route.dart';
import 'package:umdeutsch/screens/lesson_screen.dart';
import 'package:umdeutsch/lesson/lesson_question.dart';

Route<LessonResult?> lessonRoute({
  required String lessonId,
  required LessonRepository repository,
  required VoidCallback onClose,
  required ValueChanged<LessonResult> onComplete,
}) => AppPageRoute<LessonResult?>(
  builder: (_) => LessonScreen(
    lessonId: lessonId,
    repository: repository,
    onClose: onClose,
    onComplete: onComplete,
  ),
);
