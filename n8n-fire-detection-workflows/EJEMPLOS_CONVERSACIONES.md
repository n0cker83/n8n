# 💬 Ejemplos de Conversaciones con el Bot

Este documento muestra cómo se ven las interacciones reales con el bot de Telegram.

---

## 📱 Ejemplo 1: Check-in Matutino (7:00 AM)

### Bot → Empleado

```
🌅 Buenos días!

¿Ya estás en la obra?

Por favor responde:
✅ SÍ - Ya estoy en obra
❌ NO - Aún no he llegado

Proyecto: Nave Industrial ACME
Ubicación: Polígono Industrial Norte, Madrid
```

**[Botones interactivos]**
```
┌────────────────────────┐
│  ✅ SÍ - En obra       │
└────────────────────────┘
┌────────────────────────┐
│  ❌ NO - No he llegado │
└────────────────────────┘
```

### Empleado presiona: ✅ SÍ - En obra

### Bot → Empleado

```
✅ Check-in registrado!

Gracias Juan
Hora: 07:15:32

¡Buen trabajo hoy! 💪
```

---

## 📱 Ejemplo 2: Check-out Vespertino (15:00 / 3:00 PM)

### Bot → Empleado

```
🏁 Check-out - Fin de jornada

¡Hola Juan!

Es hora de reportar el progreso del día.

📋 Proyecto: Nave Industrial ACME
📍 Ubicación: Polígono Industrial Norte, Madrid

Por favor responde a las siguientes preguntas:

1️⃣ ¿Ya terminaste tu jornada?
```

**[Botones interactivos]**
```
┌──────────────────────────┐
│  ✅ Sí, he terminado     │
└──────────────────────────┘
┌──────────────────────────┐
│  ⏰ Aún trabajando       │
└──────────────────────────┘
```

### Empleado presiona: ✅ Sí, he terminado

### Bot → Empleado

```
📊 Reporte de instalación

Por favor, proporciona un resumen del estado de la obra:

🔹 ¿Qué dispositivos instalaste hoy?
🔹 ¿Cuántos de cada tipo?

Formato de ejemplo:
```
Detectores: 15
Pulsadores: 8
Sirenas: 4
Panel de control: 1
```

Escribe tu reporte:
```

### Empleado → Bot

```
Hola! Hoy instalé:

Detectores: 12
Pulsadores: 5
Sirenas: 2

El sector A está casi completo, mañana termino los últimos detectores del pasillo norte.
```

### Bot → Empleado

```
✅ Check-out registrado exitosamente!

📋 Resumen del día:

🏗️ Proyecto: Nave Industrial ACME

📦 Dispositivos instalados:
▪️ detectores: 12
▪️ pulsadores: 5
▪️ sirenas: 2

📊 Dispositivos restantes:
▪️ Detectores: 38
▪️ Pulsadores: 15
▪️ Sirenas: 8

¡Excelente trabajo hoy! 💪
¡Descansa bien! 😊
```

---

## 📱 Ejemplo 3: Empleado Aún Trabajando

### Empleado presiona: ⏰ Aún trabajando

### Bot → Empleado

```
⏰ Notado!

Cuando termines tu jornada, por favor reporta nuevamente.

¡Sigue con el buen trabajo! 💪
```

---

## 📱 Ejemplo 4: Comando /mis_proyectos

### Empleado → Bot

```
/mis_proyectos
```

### Bot → Empleado

```
🏗️ Mis Proyectos Asignados

📋 Nave Industrial ACME
ID: PRY001

📦 Dispositivos pendientes:
  🔴 Detectores: 38
  🟡 Pulsadores: 15
  🔵 Sirenas: 8
  🟢 Paneles: 1

────────────────

📋 Centro Logístico Beta
ID: PRY005

📦 Dispositivos pendientes:
  🔴 Detectores: 25
  🟡 Pulsadores: 10
  🔵 Sirenas: 5
  🟢 Paneles: 1

────────────────
```

---

## 📱 Ejemplo 5: Comando /dispositivos

### Empleado → Bot

```
/dispositivos
```

### Bot → Empleado

```
📦 Historial de Dispositivos Instalados

📅 2025-01-15 - Nave Industrial ACME
  ▪️ detectores: 12
  ▪️ pulsadores: 5
  ▪️ sirenas: 2

📅 2025-01-14 - Nave Industrial ACME
  ▪️ detectores: 10
  ▪️ pulsadores: 4
  ▪️ sirenas: 1

📅 2025-01-13 - Nave Industrial ACME
  ▪️ detectores: 8
  ▪️ pulsadores: 3
  ▪️ sirenas: 2

📅 2025-01-12 - Centro Logístico Beta
  ▪️ detectores: 15
  ▪️ pulsadores: 6
  ▪️ sirenas: 3

... (últimos 10 registros)
```

---

## 📱 Ejemplo 6: Comando /estado

### Empleado → Bot

```
/estado
```

### Bot → Empleado

```
📊 Estado de tus Proyectos

🏗️ Nave Industrial ACME (ID: PRY001)
📦 Dispositivos restantes:
  ▪️ Detectores: 38
  ▪️ Pulsadores: 15
  ▪️ Sirenas: 8
  ▪️ Paneles: 1

🏗️ Centro Logístico Beta (ID: PRY005)
📦 Dispositivos restantes:
  ▪️ Detectores: 25
  ▪️ Pulsadores: 10
  ▪️ Sirenas: 5
  ▪️ Paneles: 1
```

---

## 📱 Ejemplo 7: Comando /ayuda

### Empleado → Bot

```
/ayuda
```

### Bot → Empleado

```
🤖 Bot de Gestión de Instalaciones

Comandos disponibles:

📊 /estado - Ver estado general de proyectos
🏗️ /mis_proyectos - Ver tus proyectos asignados
📋 /proyecto - Información de todos los proyectos
📦 /dispositivos - Ver historial de instalaciones
❓ /ayuda - Mostrar esta ayuda

Uso automático:
• Check-in: 7:00 AM - Registro de entrada
• Check-out: 15:00 (3 PM) - Reporte de salida

Tips:
• Responde siempre a los mensajes automáticos
• Reporta dispositivos en formato:
  `Detectores: X`
  `Pulsadores: Y`
  `Sirenas: Z`

¡Cualquier duda, contacta a tu supervisor! 👷
```

---

## 📱 Ejemplo 8: Reporte con Formato Alternativo

El sistema es flexible y entiende diferentes formatos:

### Empleado → Bot (Variante 1)

```
Detectores 15, pulsadores 8, sirenas 4
```

### Empleado → Bot (Variante 2)

```
Hoy instalé:
- 15 detectores
- 8 pulsadores
- 4 sirenas
```

### Empleado → Bot (Variante 3)

```
15 detectores
8 pulsadores
4 sirenas
2 paneles de control
```

**Todos estos formatos serán parseados correctamente por el sistema.**

---

## 🎨 Personalización de Mensajes

Puedes personalizar todos estos mensajes editando los nodos de Telegram en n8n:

1. Abre el workflow en n8n
2. Haz click en el nodo de Telegram que quieres editar
3. Modifica el campo `text`
4. Usa Markdown para formato:
   - `*texto*` para **negrita**
   - `_texto_` para _cursiva_
   - ` ```código``` ` para bloques de código
   - `▪️` para viñetas
   - Emojis para hacerlo más visual

---

## 📝 Notas sobre el Parsing

El sistema usa expresiones regulares para detectar:

- **Detectores**: `detectores?`, `detector`, `detectores de humo`
- **Pulsadores**: `pulsadores?`, `pulsador`, `pulsador manual`
- **Sirenas**: `sirenas?`, `sirena`, `sirenas de alarma`
- **Paneles**: `panel`, `paneles?`, `panel de control`, `paneles de control`
- **Módulos**: `modulos?`, `módulo`

Los números pueden estar:
- Antes: `15 detectores`
- Después: `detectores: 15`
- Con dos puntos: `detectores:15`
- Con espacio: `detectores 15`

---

## 🔔 Notificaciones Automáticas

### Horarios predeterminados:

| Evento | Hora | Acción |
|--------|------|--------|
| Check-in | 7:00 AM | Bot envía mensaje a todos los empleados |
| Check-out | 15:00 (3 PM) | Bot envía mensaje a todos los empleados |
| Recordatorio Check-in | 9:00 AM | (Opcional) Si no respondió |
| Recordatorio Check-out | 19:00 (7 PM) | (Opcional) Si no respondió |

**Nota:** Los recordatorios son opcionales y puedes configurarlos creando workflows adicionales.

---

## ✨ Consejos para Empleados

### Para un mejor uso del sistema:

1. **Responde siempre a los mensajes automáticos** - Aunque sea tarde
2. **Usa el formato recomendado** para reportar dispositivos
3. **Sé específico** en los reportes - ayuda a la planificación
4. **Consulta /mis_proyectos** para ver tu progreso
5. **Usa /dispositivos** para ver tu historial
6. **Si tienes dudas**, usa `/ayuda`

### Formato recomendado para check-out:

```
Detectores: [número]
Pulsadores: [número]
Sirenas: [número]
Paneles: [número]

[Comentarios adicionales sobre el estado de la obra]
```

---

¡Con estos ejemplos puedes entender cómo funciona el sistema completo! 🎉
