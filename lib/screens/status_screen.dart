import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:jornada/services/schedule_service.dart';
import 'package:jornada/widgets/custom_button.dart';
import 'package:jornada/widgets/info_card.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final _service = ScheduleService();
  String _userName = 'Não cadastrado';
  List<String> _workDays = [];
  String _scheduleInfo = 'Nenhum horário configurado';
  bool _alertsActive = false;
  String _lastActivated = 'Nunca';

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final profile = await _service.getUserProfile();
    final schedule = await _service.getWorkSchedule();
    final config = await _service.getAlertConfig();

    if (mounted) {
      setState(() {
        _userName = profile?.name ?? 'Não cadastrado';
        _alertsActive = config.isActive;

        if (schedule != null && schedule.days.isNotEmpty) {
          final dayNames = {1: 'Seg', 2: 'Ter', 3: 'Qua', 4: 'Qui', 5: 'Sex', 6: 'Sáb', 7: 'Dom'};
          _workDays = schedule.getActiveDays().map((day) => dayNames[day] ?? '').toList();
          
          final firstDay = schedule.days.values.first;
          _scheduleInfo = '${firstDay.entryTime} às ${firstDay.exitTime}';
        } else {
          _workDays = [];
          _scheduleInfo = 'Nenhum horário configurado';
        }

        // Show when alerts were last activated
        if (config.isActive && config.createdAt != config.updatedAt) {
          _lastActivated = _formatLastActivated(config.updatedAt);
        } else {
          _lastActivated = 'Nunca';
        }
      });
    }
  }

  String _formatLastActivated(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return 'Há ${difference.inMinutes} min';
      }
      return 'Há ${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Ontem';
    } else {
      return '${difference.inDays} dias atrás';
    }
  }

  Future<void> _toggleAlerts() async {
    debugPrint('[StatusScreen] _toggleAlerts called, current state: $_alertsActive');
    if (_alertsActive) {
      debugPrint('[StatusScreen] Deactivating alerts...');
      await _service.deactivateAlerts();
      _showSnackBar('Alertas desativados');
    } else {
      debugPrint('[StatusScreen] Checking schedule before activation...');
      final schedule = await _service.getWorkSchedule();
      debugPrint('[StatusScreen] Schedule found: ${schedule != null}');
      if (schedule == null) {
        debugPrint('[StatusScreen] No schedule found, showing error message');
        _showSnackBar('Configure os horários primeiro');
        return;
      }
      debugPrint('[StatusScreen] Activating alerts...');
      await _service.activateAlerts();
      _showSnackBar('Alertas ativados');
    }
    debugPrint('[StatusScreen] Reloading status after toggle...');
    await _loadStatus();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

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
              Text('Status do Sistema', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Acompanhe suas configurações e alertas', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
              const SizedBox(height: 32),
              InfoCard(
                title: 'Usuário',
                subtitle: _userName,
                icon: Icons.person,
                iconColor: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              InfoCard(
                title: 'Dias de Trabalho',
                subtitle: _workDays.isEmpty ? 'Nenhum dia configurado' : _workDays.join(', '),
                icon: Icons.calendar_today,
                iconColor: theme.brightness == Brightness.light ? const Color(0xFFCE93D8) : const Color(0xFFE1BEE7),
              ),
              const SizedBox(height: 16),
              InfoCard(
                title: 'Horário',
                subtitle: _scheduleInfo,
                icon: Icons.access_time,
                iconColor: theme.brightness == Brightness.light ? const Color(0xFFFFA07A) : const Color(0xFFFFAB91),
              ),
              const SizedBox(height: 16),
              InfoCard(
                title: 'Status dos Alertas',
                subtitle: _alertsActive ? 'Ativos' : 'Desativados',
                icon: _alertsActive ? Icons.notifications_active : Icons.notifications_off,
                iconColor: _alertsActive
                    ? (theme.brightness == Brightness.light ? const Color(0xFF81C784) : const Color(0xFFA5D6A7))
                    : theme.colorScheme.error,
              ),
              const SizedBox(height: 8),
              if (_alertsActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ativos desde: $_lastActivated',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              CustomButton(
                label: _alertsActive ? 'Desativar Alertas' : 'Ativar Alertas',
                icon: _alertsActive ? Icons.notifications_off : Icons.notifications_active,
                onPressed: _toggleAlerts,
                backgroundColor: _alertsActive
                    ? theme.colorScheme.error
                    : (theme.brightness == Brightness.light ? const Color(0xFF81C784) : const Color(0xFFA5D6A7)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
