import 'package:flutter/material.dart';
import 'package:jornada/services/schedule_service.dart';
import 'package:jornada/widgets/custom_button.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = TextEditingController();
  final _service = ScheduleService();
  bool _hasExistingName = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final profile = await _service.getUserProfile();
    if (profile != null && mounted) {
      setState(() {
        _controller.text = profile.name;
        _hasExistingName = true;
      });
    }
  }

  Future<void> _saveName() async {
    if (_controller.text.trim().isEmpty) {
      _showSnackBar('Por favor, digite seu nome');
      return;
    }
    await _service.saveUserProfile(_controller.text.trim());
    setState(() {
      _hasExistingName = true;
      _isEditing = false;
    });
    _showSnackBar('Nome salvo com sucesso!');
  }

  Future<void> _editName() async {
    setState(() => _isEditing = true);
  }

  Future<void> _deleteName() async {
    final confirm = await _showConfirmDialog('Tem certeza que deseja excluir seu nome?');
    if (confirm == true) {
      await _service.deleteUserProfile();
      setState(() {
        _controller.clear();
        _hasExistingName = false;
        _isEditing = false;
      });
      _showSnackBar('Nome excluído');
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
              const SizedBox(height: 40),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.alarm, size: 80, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: Text('Bem-vindo ao\nAlerta de Ponto', textAlign: TextAlign.center, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text('Nunca mais esqueça de registrar\nseu ponto de trabalho', textAlign: TextAlign.center, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
              ),
              const SizedBox(height: 48),
              Text('Digite seu nome', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                enabled: !_hasExistingName || _isEditing,
                decoration: InputDecoration(
                  hintText: 'Seu nome completo',
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.onSurface.withValues(alpha: 0.2))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.onSurface.withValues(alpha: 0.2))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.primary, width: 2)),
                  disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.colorScheme.onSurface.withValues(alpha: 0.1))),
                ),
              ),
              const SizedBox(height: 32),
              if (!_hasExistingName || _isEditing)
                CustomButton(label: 'Salvar Nome', icon: Icons.save, onPressed: _saveName)
              else ...[
                CustomButton(label: 'Editar Nome', icon: Icons.edit, onPressed: _editName, isOutlined: true),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Excluir Nome',
                  icon: Icons.delete_outline,
                  onPressed: _deleteName,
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
