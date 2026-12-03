import 'package:fitai/features/home/new_program/new_program_page.dart';
import 'package:flutter/material.dart';

class NewProgramScene extends StatelessWidget {
  const NewProgramScene({super.key});
  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
    child: newProgramPreview(),
  );
}
