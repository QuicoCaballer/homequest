# 🏠 HomeQuest

Aplicación Android nativa desarrollada en Flutter para la gestión gamificada de inventario doméstico.

## 📋 Descripción

HomeQuest permite a los usuarios organizar el inventario de objetos en su hogar mediante un sistema de gamificación que incluye:

- Sistema de puntos y niveles
- Badges por logros
- Desafíos diarios
- Misiones con rachas
- Gestión de habitaciones con fotografías
- Objetos y contenedores

## ✨ Características Principales

### Gestión de Inventario
- ✅ Organización por habitaciones
- ✅ Objetos y contenedores (objetos que contienen otros objetos)
- ✅ Fotografías de habitaciones y objetos
- ✅ Descripciones opcionales

### Sistema de Gamificación
- **Puntos:** +10 por objeto, +50 por habitación, +100 por 50 objetos en habitación, +20 por desafío diario, +30 por misión, +50 por badge
- **Niveles:** 5 niveles desde "Principiante" hasta "Leyenda del Orden"
- **Badges:** 9 logros desbloqueables
- **Misiones diarias:** 3 misiones que resetean cada día
- **Rachas:** Sistema de días consecutivos completando misiones
- **Desafío diario:** Encontrar un objeto aleatorio del inventario escribiendo su ubicación

## 🛠️ Tecnologías Utilizadas

- **Framework:** Flutter 3.x
- **Lenguaje:** Dart
- **State Management:** Riverpod
- **Base de datos:** Hive (NoSQL local)
- **Cámara:** image_picker plugin
- **Arquitectura:** Clean Architecture con separación de capas

## 📱 Requisitos

- Flutter SDK 3.0+
- Dart 3.0+
- Android SDK (API 21+)

## 🚀 Instalación

1. Clonar el repositorio:
```bash
git clone https://github.com/TU_USUARIO/homequest.git
cd homequest
```

2. Instalar dependencias:
```bash
flutter pub get
```

3. Generar archivos de Hive:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. Ejecutar la aplicación:
```bash
flutter run
```

## 📂 Estructura del Proyecto
```
lib/
├── main.dart
├── models/                      # Modelos de datos (Hive)
│   ├── room.dart
│   ├── item.dart
│   ├── user_progress.dart
│   └── daily_challenge.dart
├── services/                    # Lógica de negocio
│   ├── database_service.dart
│   └── gamification_service.dart
├── providers/                   # Gestión de estado (Riverpod)
│   └── app_providers.dart
└── screens/                     # Interfaces de usuario
    ├── home_screen.dart
    ├── room_detail_screen.dart
    ├── container_detail_screen.dart
    ├── add_room_screen.dart
    ├── add_item_screen.dart
    ├── profile_screen.dart
    └── daily_challenge_screen.dart
```

## 👨‍💻 Autor

Proyecto Universitario - [Tu Nombre]

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la Licencia MIT.
