# ⏰ Alerta de Ponto

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![Status](https://img.shields.io/badge/status-em%20desenvolvimento-yellow?style=for-the-badge)](https://github.com/joaopaulosantospe/alerta-ponto)

Um aplicativo Flutter inteligente para gerenciamento de horários de trabalho, projetado para ajudar profissionais a manterem a pontualidade. Com alertas sonoros e de voz personalizados, o Alerta de Ponto garante que você nunca esqueça de registrar seus horários de entrada e saída, funcionando perfeitamente mesmo offline.

## 📱 Screenshots

<p align="center">
  <img src="assets/screenshots/welcome_screen.png" alt="Tela de Boas-vindas" width="200" style="margin: 10px;">
  <img src="assets/screenshots/schedule_config.png" alt="Configuração de Horários" width="200" style="margin: 10px;">
  <img src="assets/screenshots/status_screen.png" alt="Status do Sistema" width="200" style="margin: 10px;">
</p>

> *Capturas de tela do aplicativo mostrando a interface intuitiva e moderna*

## ✨ Funcionalidades

- **👤 Cadastro de Perfil**: Registre seu nome e personalize sua experiência
- **⏰ Configuração de Horários**: Defina horários de entrada e saída para cada dia da semana
- **🔔 Alertas Inteligentes**: Notificações sonoras e de voz personalizadas
- **📱 Funcionamento Offline**: Totalmente funcional sem conexão com internet
- **✏️ Gerenciamento Flexível**: Edite ou exclua horários conforme necessário
- **🎨 Interface Moderna**: Design limpo e intuitivo seguindo as melhores práticas do Material Design

## 🏗️ Arquitetura do Projeto

```
lib/
├── main.dart                 # Ponto de entrada da aplicação
├── theme.dart                # Configurações de tema e estilo
├── models/                   # Modelos de dados
│   ├── alert_config.dart
│   ├── user_profile.dart
│   └── work_schedule.dart
├── screens/                  # Telas da aplicação
│   ├── home_navigation.dart
│   ├── schedule_config_screen.dart
│   ├── splash_screen.dart
│   ├── status_screen.dart
│   └── welcome_screen.dart
├── services/                 # Serviços e lógica de negócio
│   ├── notification_service.dart
│   ├── schedule_service.dart
│   ├── storage_service.dart
│   ├── visual_notification_service.dart
│   ├── web_notifications.dart
│   └── web_notifications_stub.dart
└── widgets/                  # Componentes reutilizáveis
    ├── custom_button.dart
    ├── day_selector.dart
    ├── info_card.dart
    ├── notification_overlay.dart
    └── time_picker_field.dart
```

## 🚀 Instalação e Execução

### Pré-requisitos

- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- Android Studio ou Visual Studio Code com Flutter extension

### Passos para Execução

1. **Clone o repositório**
   ```bash
   git clone https://github.com/joaopaulosantospe/alerta-ponto.git
   cd alerta-ponto
   ```

2. **Instale as dependências**
   ```bash
   flutter pub get
   ```

3. **Execute o aplicativo**
   ```bash
   # Para Android
   flutter run

   # Para iOS (apenas macOS)
   flutter run --device-id=<device_id>

   # Para Web
   flutter run -d web-server --web-port=8080
   ```

## 🧪 Testes

Execute os testes incluídos no projeto:

```bash
flutter test
```

## 📦 Build e Distribuição

### Android APK
```bash
flutter build apk --release
```

### iOS (apenas macOS)
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🛠️ Tecnologias Utilizadas

- **Framework**: Flutter
- **Linguagem**: Dart
- **Persistência**: Shared Preferences
- **Notificações**: Flutter Local Notifications
- **Ícones**: Flutter Launcher Icons
- **Fonte**: Google Fonts

## 🧠 Roadmap

- [ ] Suporte a múltiplos alertas diários
- [ ] Sincronização com calendário do dispositivo
- [ ] Backup e restauração em nuvem
- [ ] Modo escuro/claro
- [ ] Widgets para tela inicial
- [ ] Relatórios de pontualidade
- [ ] Integração com sistemas de ponto externos

## 🤝 Contribuição

Contribuições são bem-vindas! Siga estes passos:

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📝 Licença

Este projeto está licenciado sob a Licença MIT - veja o arquivo [LICENSE](LICENSE) para detalhes.

## 👨‍💻 Desenvolvedor

**João Paulo Santos**
- 📍 Supervisor de Leitura — Ceneged
- 💼 [GitHub](https://github.com/joaopaulosantospe)
- 📧 [LinkedIn](https://linkedin.com/in/joaopaulosantospe)

---

*"Pontualidade é a chave do sucesso profissional. Com o Alerta de Ponto, transforme a disciplina em um hábito automático."*

## 📚 Recursos Adicionais

- [Documentação Oficial do Flutter](https://docs.flutter.dev/)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)
- [Material Design Guidelines](https://material.io/design)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
