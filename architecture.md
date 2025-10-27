# Arquitetura - Alerta de Ponto

## Visão Geral
App mobile para gerenciar lembretes de ponto com notificações automáticas, armazenamento local e interface moderna.

## Funcionalidades MVP
1. Cadastro e gerenciamento de nome do usuário
2. Configuração de horários de entrada/saída por dia da semana
3. Notificações automáticas persistentes (mesmo offline/fechado)
4. Tela de status mostrando configurações e alertas ativos
5. Armazenamento local persistente

## Estrutura de Arquivos

### Models (lib/models/)
- **user_profile.dart**: Nome do usuário
- **work_schedule.dart**: Horários de entrada/saída por dia da semana
- **alert_config.dart**: Configuração de alertas (ativo/inativo)

### Services (lib/services/)
- **storage_service.dart**: Gerencia SharedPreferences para persistência local
- **notification_service.dart**: Gerencia notificações locais com flutter_local_notifications
- **schedule_service.dart**: Orquestra horários e agendamento de notificações

### Screens (lib/screens/)
- **welcome_screen.dart**: Tela inicial com cadastro de nome
- **schedule_config_screen.dart**: Configuração de dias e horários
- **status_screen.dart**: Visualização de status e controle de alertas
- **home_navigation.dart**: Navegação principal com bottom navigation

### Widgets (lib/widgets/)
- **day_selector.dart**: Seletor de dias da semana
- **time_picker_field.dart**: Campo customizado para seleção de horário
- **custom_button.dart**: Botão com design moderno
- **info_card.dart**: Card para exibir informações

## Fluxo de Implementação
1. Adicionar dependências (shared_preferences, flutter_local_notifications)
2. Criar models com toJson/fromJson
3. Implementar storage_service para persistência
4. Implementar notification_service com notificações persistentes
5. Implementar schedule_service para orquestrar lógica
6. Criar widgets reutilizáveis
7. Implementar telas (welcome, config, status)
8. Configurar navegação principal
9. Atualizar theme com cores suaves e modernas
10. Adicionar permissões Android/iOS para notificações
11. Compilar e testar

## Considerações Técnicas
- Notificações devem repetir até confirmação
- Dados persistem em SharedPreferences
- Notificações funcionam mesmo com app fechado
- Interface moderna, não-Material Design, com cores suaves
- Fonte sofisticada (já usando Inter via Google Fonts)
