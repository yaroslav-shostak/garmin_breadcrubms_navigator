# Breadcrumb Navigator

**Легкий навігаційний застосунок для Garmin Venu Sq 2** | **Lightweight navigation app for Garmin Venu Sq 2**

## Опис | Description

**🇺🇦 Українська:**
Breadcrumb Navigator — це мінімалістичний GPS-трекер, який візуалізує ваш пройдений шлях у вигляді "сліду крихт" на екрані годинника. Він дозволяє легко повернутися до точки старту без використання вбудованих карт.

**🇬🇧 English:**
Breadcrumb Navigator is a minimalist GPS tracker that visualizes your traveled path as a "breadcrumb trail" on your watch screen. It allows you to easily return to your starting point without using built-in maps.

## Особливості | Features

- ✅ Відстеження GPS-треку в реальному часі | Real-time GPS track recording
- ✅ Візуалізація шляху неоновою зеленою лінією | Path visualization with neon green line
- ✅ Навігаційний HUD (компас, відстань, координати) | Navigation HUD (compass, distance, coordinates)
- ✅ Автоматичне та ручне зумування | Auto and manual zoom
- ✅ Точки інтересу (waypoints) | Waypoints
- ✅ Оптимізація для AMOLED (чорний фон) | AMOLED-optimized (black background)
- ✅ Підтримка української та англійської мов | Ukrainian and English language support

## Системні вимоги | System Requirements

- **Пристрій | Device:** Garmin Venu Sq 2
- **API рівень | API Level:** Connect IQ 4.0.0+
- **Датчики | Sensors:** GPS/GLONASS/Galileo, Compass

## Керування | Controls

| Дія | Action | Керування | Control |
|------|--------|-----------|---------|
| Старт/Пауза запису | Start/Pause recording | Верхня кнопка | Top button |
| Меню налаштувань | Settings menu | Нижня кнопка | Bottom button |
| Скинути зум | Reset zoom | Подвійний тап | Double tap |
| Поставити мітку | Place waypoint | Довгий тап | Long press |
| Змінити зум | Change zoom | Свайпи | Swipe gestures |

## Розробка | Development

### Встановлення SDK | SDK Installation

1. Завантажте Connect IQ SDK: https://developer.garmin.com/connect-iq/sdk/
2. Встановіть Visual Studio Code з розширенням Monkey C
3. Створіть developer key через Garmin Developer Portal

### Збірка | Build

```bash
# Компіляція | Compile
monkeyc -o breadcrumb.prg -f monkey.jungle -y /path/to/developer_key -d venusq2

# Запуск у симуляторі | Run in simulator
connectiq
```

### Тестування | Testing

Використовуйте Connect IQ симулятор для тестування з симульованими GPS-маршрутами.
Use the Connect IQ simulator for testing with simulated GPS routes.

## Обмеження | Limitations

- Пам'ять обмежена ~128 КБ RAM | Memory limited to ~128 KB RAM
- Максимум ~1000 точок треку (з автоспрощенням) | Maximum ~1000 track points (with auto-simplification)
- Обмежена робота в фоні | Limited background operation

## Майбутні функції (V2.0) | Future Features (V2.0)

- Експорт треку у .FIT формат | Export track to .FIT format
- Завантаження GPX-маршрутів | GPX route loading
- Більше типів waypoints | More waypoint types

## Ліцензія | License

MIT License

## Автор | Author

Created for Garmin Venu Sq 2 users who need simple, reliable navigation without maps.
