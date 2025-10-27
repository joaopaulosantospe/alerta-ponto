import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:jornada/models/work_schedule.dart';
import 'package:jornada/services/schedule_service.dart';
import 'package:jornada/widgets/custom_button.dart';
import 'package:jornada/widgets/day_selector.dart';
import 'package:jornada/widgets/time_picker_field.dart';

class ScheduleConfigScreen extends StatefulWidget {
  const ScheduleConfigScreen({super.key});

  @override
  State<ScheduleConfigScreen> createState() => _ScheduleConfigScreenState();
}

class _ScheduleConfigScreenState extends State<ScheduleConfigScreen> {
  final _service = ScheduleService();
  final Set<int> _selectedDays = {};
  String _entryTime = '09:00';
  String _exitTime = '18:00';
  bool _hasExistingSchedule = false;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    final schedule = await _service.getWorkSchedule();
    if (schedule != null && mounted) {
      setState(() {
        _selectedDays.addAll(schedule.days.keys);
        if (schedule.days.isNotEmpty) {
          final firstDay = schedule.days.values.first;
          _entryTime = firstDay.entryTime;
          _exitTime = firstDay.exitTime;
        }
        _hasExistingSchedule = true;
      });
    }
  }

  Future<void> _saveSchedule() async {
    if (_selectedDays.isEmpty) {
      _showSnackBar('Selecione pelo menos um dia da semana');
      return;
    }

    final profile = await _service.getUserProfile();
    if (profile == null) {
      _showSnackBar('Por favor, cadastre seu nome primeiro');
      return;
    }

    final scheduleDays = <int, DaySchedule>{};
    for (final day in _selectedDays) {
      scheduleDays[day] = DaySchedule(entryTime: _entryTime, exitTime: _exitTime);
    }

    await _service.saveWorkSchedule(scheduleDays);
    setState(() => _hasExistingSchedule = true);
    _showSnackBar('Horários salvos com sucesso!');
  }

  Future<void> _activateAlerts() async {
    debugPrint('[ScheduleConfigScreen] _activateAlerts called');
    final schedule = await _service.getWorkSchedule();
    debugPrint('[ScheduleConfigScreen] Schedule found: ${schedule != null}');
    if (schedule == null) {
      debugPrint('[ScheduleConfigScreen] No schedule found, showing error');
      _showSnackBar('Salve os horários primeiro');
      return;
    }

    debugPrint('[ScheduleConfigScreen] Activating alerts...');
    await _service.activateAlerts();
    _showSnackBar('Alertas ativados! Você receberá notificações nos horários configurados.');
  }

  Future<void> _deleteSchedule() async {
    final confirm = await _showConfirmDialog('Tem certeza? Isso excluirá todos os horários e cancelará os alertas.');
    if (confirm == true) {
      await _service.deleteWorkSchedule();
      setState(() {
        _selectedDays.clear();
        _entryTime = '09:00';
        _exitTime = '18:00';
        _hasExistingSchedule = false;
      });
      _showSnackBar('Configuração excluída');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  Future<bool?> _showConfirmDialog(String message) => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Confirmação'),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text('Configuração de\nHorários', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Selecione os dias e defina seus horários de trabalho', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
              const SizedBox(height: 32),
              Text('Dias da Semana', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              DaySelector(
                selectedDays: _selectedDays,
                onDayToggle: (day) => setState(() {
                  if (_selectedDays.contains(day)) {
                    _selectedDays.remove(day);
                  } else {
                    _selectedDays.add(day);
                  }
                }),
              ),
              const SizedBox(height: 32),
              Text('Horários', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TimePickerField(
                label: 'Horário de Entrada',
                value: _entryTime,
                icon: Icons.wb_sunny_outlined,
                onTimeSelected: (time) => setState(() => _entryTime = time),
              ),
              const SizedBox(height: 12),
              TimePickerField(
                label: 'Horário de Saída',
                value: _exitTime,
                icon: Icons.nightlight_outlined,
                onTimeSelected: (time) => setState(() => _exitTime = time),
              ),
              const SizedBox(height: 32),
              CustomButton(label: 'Salvar Horários', icon: Icons.save, onPressed: _saveSchedule),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Ativar Alertas',
                icon: Icons.notifications_active,
                onPressed: _activateAlerts,
                backgroundColor: theme.brightness == Brightness.light ? const Color(0xFF81C784) : const Color(0xFFA5D6A7),
              ),
              if (_hasExistingSchedule) ...[
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Excluir Configuração',
                  icon: Icons.delete_outline,
                  onPressed: _deleteSchedule,
                  backgroundColor: theme.colorScheme.error,
                  isOutlined: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
