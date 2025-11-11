# 🔥 Sistema de Gestión de Instalaciones - Detección de Incendios

Sistema automatizado de check-in/check-out para empleados que realizan instalaciones de sistemas de detección de incendios en naves industriales, con gestión automática de inventario de dispositivos.

## 📋 Descripción

Este sistema permite:

✅ **Check-in automático** (7:00 - 10:00 AM)
- Envío automático de mensaje de entrada a empleados
- Registro de llegada a obra
- Almacenamiento en Google Sheets

✅ **Check-out automático** (15:00 - 20:00 / 3:00 - 8:00 PM)
- Solicitud de reporte de fin de jornada
- Recopilación de dispositivos instalados
- Actualización automática de inventario
- Cálculo de dispositivos restantes

✅ **Gestión de inventario**
- Base de datos de proyectos y dispositivos
- Seguimiento automático de instalaciones
- Consultas por comandos de Telegram
- Historial completo de instalaciones

✅ **Comandos interactivos**
- `/mis_proyectos` - Ver proyectos asignados
- `/estado` - Estado general de proyectos
- `/dispositivos` - Historial de instalaciones
- `/ayuda` - Ayuda y comandos disponibles

---

## 🏗️ Arquitectura del Sistema

```
┌─────────────────────┐
│  Telegram Bot API   │
│  (Comunicación)     │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│       n8n           │
│  (Automatización)   │
│                     │
│  • Workflow 1:      │
│    Check-in 7AM     │
│                     │
│  • Workflow 2:      │
│    Check-out 3PM    │
│                     │
│  • Workflow 3:      │
│    Comandos         │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Google Sheets API  │
│  (Base de datos)    │
│                     │
│  • Empleados        │
│  • Proyectos        │
│  • Registros        │
│  • Inventario       │
└─────────────────────┘
```

---

## 🚀 Requisitos Previos

### Software necesario:
- ✅ [n8n](https://n8n.io) instalado (self-hosted o n8n Cloud)
- ✅ Cuenta de Google con acceso a Google Sheets
- ✅ Bot de Telegram creado con [@BotFather](https://t.me/botfather)

### Conocimientos básicos:
- Uso de n8n
- Creación de bots de Telegram
- Google Sheets básico

---

## 📦 Contenido del Paquete

```
n8n-fire-detection-workflows/
│
├── 01-checkin-workflow.json          # Workflow de check-in matutino
├── 02-checkout-workflow.json         # Workflow de check-out vespertino
├── 03-inventory-management-workflow.json  # Workflow de comandos
├── GOOGLE_SHEETS_ESTRUCTURA.md       # Estructura de Google Sheets
└── README.md                         # Este archivo
```

---

## ⚙️ Instalación y Configuración

### 📝 Paso 1: Crear el Bot de Telegram

1. Abre Telegram y busca [@BotFather](https://t.me/botfather)
2. Envía el comando `/newbot`
3. Sigue las instrucciones y elige un nombre y username
4. **Guarda el token del bot** que te proporciona (ejemplo: `123456789:ABCdefGHIjklMNOpqrsTUVwxyz`)
5. Configura el bot:
   ```
   /setdescription - Bot de gestión de instalaciones
   /setcommands - Configurar comandos
   ```

6. Configura los comandos del bot:
   ```
   mis_proyectos - Ver mis proyectos asignados
   estado - Estado general de proyectos
   dispositivos - Historial de instalaciones
   ayuda - Ayuda y comandos
   ```

---

### 📊 Paso 2: Configurar Google Sheets

1. Ve a [Google Sheets](https://sheets.google.com)
2. Crea un nuevo documento
3. Nómbralo: **"Sistema Gestión Instalaciones - Detección Incendios"**
4. **Copia el ID del documento** de la URL:
   ```
   https://docs.google.com/spreadsheets/d/ESTE_ES_EL_ID/edit
   ```
5. Sigue las instrucciones en **[GOOGLE_SHEETS_ESTRUCTURA.md](GOOGLE_SHEETS_ESTRUCTURA.md)** para crear las hojas y columnas

---

### 🔧 Paso 3: Configurar n8n

#### 3.1 Credenciales de Google Sheets

1. En n8n, ve a: **Settings → Credentials**
2. Crea nueva credencial: **Google Sheets OAuth2 API**
3. Sigue el proceso de autenticación
4. Guarda la credencial

#### 3.2 Credenciales de Telegram

1. En n8n, ve a: **Settings → Credentials**
2. Crea nueva credencial: **Telegram API**
3. Pega el **token del bot** de BotFather
4. Guarda la credencial

#### 3.3 Variable de entorno

1. En n8n, configura la variable de entorno:
   - Variable: `GOOGLE_SHEET_ID`
   - Valor: El ID que copiaste de Google Sheets

**Alternativa:** Si no usas variables de entorno, edita manualmente cada nodo de Google Sheets en los workflows y reemplaza `={{ $env.GOOGLE_SHEET_ID }}` con tu ID real.

---

### 📥 Paso 4: Importar Workflows

1. En n8n, ve a **Workflows**
2. Click en **Import from File**
3. Importa los 3 archivos JSON:
   - `01-checkin-workflow.json`
   - `02-checkout-workflow.json`
   - `03-inventory-management-workflow.json`

4. Para cada workflow importado:
   - Abre el workflow
   - Verifica que las credenciales estén asignadas correctamente
   - Revisa los nodos de Google Sheets y Telegram
   - Haz click en **Execute Workflow** para probar

---

### 🔑 Paso 5: Obtener Telegram Chat IDs

Para que el sistema funcione, necesitas el **Chat ID** de cada empleado:

**Método 1 - Usar n8n:**
1. Activa temporalmente el workflow 3 (Comandos)
2. Haz que cada empleado envíe `/start` al bot
3. En n8n, revisa los logs del nodo "Telegram - Comandos"
4. Copia el campo `message.from.id` - ese es el Chat ID
5. Añade el Chat ID a la hoja "Empleados" en Google Sheets

**Método 2 - API directa:**
```bash
# Reemplaza <TU_BOT_TOKEN> con tu token
curl https://api.telegram.org/bot<TU_BOT_TOKEN>/getUpdates
```

---

### ✅ Paso 6: Activar los Workflows

1. **Workflow 1 - Check-in:** Click en **Active** (toggle en la esquina superior)
2. **Workflow 2 - Check-out:** Click en **Active**
3. **Workflow 3 - Comandos:** Click en **Active**

---

## 🎯 Uso del Sistema

### Para Empleados:

#### Check-in (7:00 AM)
El bot enviará automáticamente:
```
🌅 Buenos días!

¿Ya estás en la obra?

Por favor responde:
✅ SÍ - Ya estoy en obra
❌ NO - Aún no he llegado

Proyecto: Nave Industrial ACME
Ubicación: Madrid
```

**Acción:** El empleado presiona el botón correspondiente.

---

#### Check-out (15:00 / 3:00 PM)
El bot enviará:
```
🏁 Check-out - Fin de jornada

¡Hola Juan!

Es hora de reportar el progreso del día.

📋 Proyecto: Nave Industrial ACME
📍 Ubicación: Madrid

Por favor responde a las siguientes preguntas:

1️⃣ ¿Ya terminaste tu jornada?
```

Después de confirmar, pedirá:
```
📊 Reporte de instalación

Por favor, proporciona un resumen del estado de la obra:

🔹 ¿Qué dispositivos instalaste hoy?
🔹 ¿Cuántos de cada tipo?

Formato de ejemplo:
Detectores: 15
Pulsadores: 8
Sirenas: 4
Panel de control: 1

Escribe tu reporte:
```

**Acción:** El empleado escribe su reporte en formato texto.

**Ejemplo de respuesta del empleado:**
```
Detectores: 12
Pulsadores: 5
Sirenas: 2
Avance: 60% del sector A completado
```

El sistema:
- ✅ Parsea los dispositivos mencionados
- ✅ Actualiza el inventario del proyecto
- ✅ Resta los dispositivos instalados del total
- ✅ Guarda el registro en Google Sheets
- ✅ Envía confirmación con resumen

---

#### Comandos disponibles (cualquier momento)

| Comando | Descripción | Ejemplo de uso |
|---------|-------------|----------------|
| `/mis_proyectos` | Ver proyectos asignados a ti | `/mis_proyectos` |
| `/estado` | Estado general de todos tus proyectos | `/estado` |
| `/dispositivos` | Historial de tus instalaciones | `/dispositivos` |
| `/ayuda` | Mostrar ayuda y comandos | `/ayuda` |

---

### Para Administradores:

#### Ver registros
1. Abre Google Sheets
2. Ve a la hoja **Registros**
3. Verás todos los check-ins y check-outs

#### Ver inventario
1. Abre Google Sheets
2. Ve a la hoja **Inventario**
3. Verás el historial de instalaciones día a día

#### Actualizar proyectos
1. Abre Google Sheets
2. Ve a la hoja **Proyectos**
3. Actualiza los dispositivos restantes manualmente si es necesario

---

## 📊 Ejemplo de Flujo Completo

### Día típico de trabajo:

```
07:00 → Bot envía check-in
07:15 → Juan responde "✅ SÍ - En obra"
07:15 → Sistema registra entrada en Google Sheets

... Juan trabaja durante el día ...

15:00 → Bot envía check-out
15:30 → Juan responde "✅ Sí, he terminado"
15:30 → Bot solicita reporte de dispositivos
15:32 → Juan escribe: "Detectores: 15, Pulsadores: 8, Sirenas: 3"
15:32 → Sistema:
        • Guarda registro en hoja "Registros"
        • Actualiza inventario en hoja "Inventario"
        • Resta dispositivos del proyecto en hoja "Proyectos"
        • Envía confirmación a Juan con resumen
```

---

## 🔧 Personalización

### Cambiar horarios de check-in/check-out

1. Abre el workflow en n8n
2. Busca el nodo **"Schedule Trigger"**
3. Edita la expresión cron:
   - Check-in: `0 7 * * *` (7:00 AM) → Cambia el `7` por la hora deseada
   - Check-out: `0 15 * * *` (15:00 / 3 PM) → Cambia el `15` por la hora deseada

### Añadir más tipos de dispositivos

1. Edita el workflow 2 (Check-out)
2. Busca el nodo **"Parsear Dispositivos"**
3. Añade nuevos patrones regex:
   ```javascript
   const match6 = linea.match(/(tu_dispositivo)[:\\s]*(\\d+)/i);
   if (match6) dispositivos.tu_dispositivo = parseInt(match6[2]);
   ```

4. Actualiza Google Sheets añadiendo columnas para los nuevos dispositivos

### Cambiar idioma de mensajes

1. Edita cada nodo de Telegram
2. Modifica el campo `text` con los nuevos mensajes
3. Mantén el formato Markdown si deseas texto en negrita o formato

---

## 🐛 Solución de Problemas

### El bot no envía mensajes
- ✅ Verifica que los workflows estén **activos**
- ✅ Comprueba las credenciales de Telegram
- ✅ Asegúrate de que el token del bot sea correcto

### No se guardan datos en Google Sheets
- ✅ Verifica las credenciales de Google Sheets
- ✅ Comprueba que la cuenta tenga permisos de **editor**
- ✅ Verifica que el `GOOGLE_SHEET_ID` sea correcto
- ✅ Confirma que las hojas tengan los nombres exactos

### Los empleados no reciben mensajes
- ✅ Verifica que el **Telegram Chat ID** sea correcto en Google Sheets
- ✅ Asegúrate de que el empleado haya iniciado conversación con el bot (`/start`)
- ✅ Comprueba los logs de n8n para errores

### El inventario no se actualiza
- ✅ Verifica que el proyecto tenga el **Chat ID del empleado** asignado
- ✅ Comprueba que el formato del mensaje del empleado sea correcto
- ✅ Revisa el nodo "Parsear Dispositivos" para ver qué se detectó

### Errores de parsing de dispositivos
- ✅ Asegúrate de que el empleado use el formato: `Detectores: 15`
- ✅ Acepta variaciones: "Detectores: 15", "15 detectores", "detectores 15"
- ✅ Revisa los logs del nodo "Parsear Dispositivos"

---

## 📈 Mejoras Futuras

Ideas para expandir el sistema:

- 📸 **Fotos de instalaciones:** Permitir que empleados suban fotos de la obra
- 📍 **Geolocalización:** Verificar ubicación real del empleado
- 📊 **Dashboard:** Panel de control visual con estadísticas
- 📧 **Notificaciones email:** Enviar resumen diario por email
- 🤖 **IA para parsing:** Usar GPT para interpretar reportes más complejos
- 🗓️ **Planificación:** Asignar tareas diarias a empleados
- ⚠️ **Alertas:** Notificar si un proyecto se retrasa
- 📝 **Reportes automáticos:** Generar PDFs con resumen semanal/mensual

---

## 🤝 Contribuciones

Si mejoras estos workflows, considera:
1. Documentar los cambios
2. Compartir en la comunidad de n8n
3. Crear un PR si es un proyecto open source

---

## 📄 Licencia

Este proyecto se proporciona tal cual, sin garantías. Úsalo libremente y adáptalo a tus necesidades.

---

## 📞 Soporte

Para problemas o preguntas:
1. Revisa la documentación de [n8n](https://docs.n8n.io)
2. Consulta la [comunidad de n8n](https://community.n8n.io)
3. Verifica la [documentación de Telegram Bot API](https://core.telegram.org/bots/api)

---

## ✨ Características Destacadas

🚀 **Automatización completa** - Sin intervención manual necesaria
📊 **Tracking en tiempo real** - Visibilidad instantánea del progreso
📱 **Interfaz simple** - Los empleados solo necesitan Telegram
☁️ **Cloud-ready** - Funciona con n8n Cloud o self-hosted
🔒 **Seguro** - Usa OAuth2 para Google Sheets
🌍 **Multiproyecto** - Gestiona múltiples obras simultáneamente
📈 **Escalable** - Añade empleados y proyectos fácilmente
💾 **Historial completo** - Todos los registros guardados

---

## 🎉 ¡Listo para usar!

Tu sistema de gestión de instalaciones está configurado y listo.

**Próximos pasos:**
1. ✅ Añade tus empleados en Google Sheets
2. ✅ Crea tus proyectos con los dispositivos
3. ✅ Activa los workflows en n8n
4. ✅ Espera a que tus empleados reciban el primer check-in

¡Buena suerte con tus instalaciones! 🔥🚒

---

**Desarrollado con ❤️ para mejorar la gestión de instalaciones de sistemas de detección de incendios**
