# Estructura de Google Sheets para el Sistema de Gestión

Este documento describe la estructura necesaria para las hojas de cálculo de Google Sheets que utilizan los workflows de n8n.

## 📊 Crear un nuevo Google Sheet

1. Ve a [Google Sheets](https://sheets.google.com)
2. Crea un nuevo documento
3. Anota el **ID del documento** de la URL (necesario para configurar n8n)
   - Ejemplo: `https://docs.google.com/spreadsheets/d/ESTE_ES_EL_ID/edit`

---

## 📋 Hojas Necesarias

### 1️⃣ Hoja: **Empleados**

**Columnas:**

| A | B | C | D | E |
|---|---|---|---|---|
| ID | Nombre | Telegram_Chat_ID | Proyecto_Actual | Ubicación |

**Ejemplo de datos:**

| ID | Nombre | Telegram_Chat_ID | Proyecto_Actual | Ubicación |
|---|---|---|---|---|
| 1 | Juan Pérez | 123456789 | Nave Industrial ACME | Madrid |
| 2 | María García | 987654321 | Centro Logístico XYZ | Barcelona |
| 3 | Pedro López | 555666777 | Almacén Global | Valencia |

**Notas:**
- El `Telegram_Chat_ID` es el ID único del usuario en Telegram
- Para obtenerlo, haz que el empleado envíe `/start` al bot y usa el nodo "Get Updates" en n8n
- La primera fila debe contener los encabezados

---

### 2️⃣ Hoja: **Proyectos**

**Columnas:**

| A | B | C | D | E | F | G |
|---|---|---|---|---|---|---|
| ID_Proyecto | Nombre_Proyecto | Detectores_Total | Pulsadores_Total | Sirenas_Total | Paneles_Total | Empleado_ID |

**Ejemplo de datos:**

| ID_Proyecto | Nombre_Proyecto | Detectores_Total | Pulsadores_Total | Sirenas_Total | Paneles_Total | Empleado_ID |
|---|---|---|---|---|---|---|
| PRY001 | Nave Industrial ACME | 50 | 20 | 10 | 2 | 123456789 |
| PRY002 | Centro Logístico XYZ | 80 | 30 | 15 | 3 | 987654321 |
| PRY003 | Almacén Global | 40 | 15 | 8 | 1 | 555666777 |

**Notas:**
- Los números representan dispositivos **pendientes de instalar**
- El workflow restará automáticamente los dispositivos instalados cada día
- `Empleado_ID` debe coincidir con el `Telegram_Chat_ID` de la hoja Empleados

---

### 3️⃣ Hoja: **Registros**

**Columnas:**

| A | B | C | D | E | F | G | H |
|---|---|---|---|---|---|---|---|
| Fecha | Hora | Empleado_ID | Empleado_Nombre | Tipo | Status | Mensaje | Timestamp |

**Ejemplo de datos:**

| Fecha | Hora | Empleado_ID | Empleado_Nombre | Tipo | Status | Mensaje | Timestamp |
|---|---|---|---|---|---|---|---|
| 2025-01-15 | 07:30:00 | 123456789 | Juan Pérez | Check-in | En obra | - | 2025-01-15T07:30:00Z |
| 2025-01-15 | 16:00:00 | 123456789 | Juan Pérez | Check-out | Completado | Instalados: Detectores 12, Pulsadores 5 | 2025-01-15T16:00:00Z |

**Notas:**
- Esta hoja se llena **automáticamente** por los workflows
- No es necesario agregar datos manualmente
- Guarda el historial completo de check-ins y check-outs

---

### 4️⃣ Hoja: **Inventario**

**Columnas:**

| A | B | C | D | E | F | G | H |
|---|---|---|---|---|---|---|---|
| Fecha | Proyecto_ID | Proyecto_Nombre | Dispositivos_Instalados_JSON | Detectores_Restantes | Pulsadores_Restantes | Sirenas_Restantes | Empleado_ID |

**Ejemplo de datos:**

| Fecha | Proyecto_ID | Proyecto_Nombre | Dispositivos_Instalados_JSON | Detectores_Restantes | Pulsadores_Restantes | Sirenas_Restantes | Empleado_ID |
|---|---|---|---|---|---|---|---|
| 2025-01-15 | PRY001 | Nave ACME | {"detectores":12,"pulsadores":5,"sirenas":2} | 38 | 15 | 8 | 123456789 |
| 2025-01-16 | PRY001 | Nave ACME | {"detectores":10,"pulsadores":4,"sirenas":1} | 28 | 11 | 7 | 123456789 |

**Notas:**
- Esta hoja se llena **automáticamente** durante el check-out
- Mantiene un historial de instalaciones día a día
- Los "Restantes" se calculan automáticamente

---

## 🔧 Configuración Inicial

### Paso 1: Crear las hojas
1. En tu Google Sheet, crea 4 pestañas con los nombres exactos:
   - `Empleados`
   - `Proyectos`
   - `Registros`
   - `Inventario`

### Paso 2: Agregar encabezados
2. Copia los encabezados de cada tabla en la **fila 1** de cada hoja

### Paso 3: Agregar datos de empleados y proyectos
3. Completa las hojas `Empleados` y `Proyectos` con tus datos
4. Las hojas `Registros` e `Inventario` se llenarán automáticamente

### Paso 4: Permisos
5. Asegúrate de que la cuenta de Google asociada a n8n tenga permisos de **editor** en el documento

---

## 📱 Obtener el Telegram Chat ID

Para obtener el `Telegram_Chat_ID` de cada empleado:

1. Crea el bot en Telegram usando [@BotFather](https://t.me/botfather)
2. Guarda el **token del bot**
3. Haz que cada empleado envíe `/start` al bot
4. En n8n, usa un nodo "Telegram Trigger" para capturar el mensaje
5. El campo `message.from.id` contiene el Chat ID
6. Anota ese número en la hoja `Empleados`

**Método alternativo:** Usa el comando en Telegram:
```
https://api.telegram.org/bot<TU_BOT_TOKEN>/getUpdates
```

---

## 🎨 Formato Recomendado

Para mejor visualización:

1. **Encabezados:** Fondo gris oscuro, texto en negrita
2. **Registros Check-in:** Fondo verde claro
3. **Registros Check-out:** Fondo azul claro
4. **Congelar primera fila:** Para ver siempre los encabezados

---

## 🔄 Mantenimiento

### Actualizar dispositivos restantes
Si necesitas actualizar manualmente los dispositivos restantes:

1. Ve a la hoja `Proyectos`
2. Modifica las columnas C, D, E, F según corresponda
3. El sistema usará estos valores en el próximo check-out

### Agregar nuevo empleado
1. Agrega una fila en `Empleados` con sus datos
2. Asegúrate de obtener su `Telegram_Chat_ID`
3. Asigna un proyecto en `Proyectos` usando su Chat ID

### Agregar nuevo proyecto
1. Agrega una fila en `Proyectos`
2. Asigna un `ID_Proyecto` único
3. Completa todos los dispositivos totales
4. Asigna un empleado con su Chat ID

---

## ⚠️ Importante

- **NO elimines las hojas o cambies sus nombres**
- **NO modifiques los encabezados de las columnas**
- Las hojas `Registros` e `Inventario` se llenan automáticamente
- Si actualizas dispositivos en `Proyectos`, hazlo al inicio del día

---

## 📧 Soporte

Si tienes problemas con la configuración:
1. Verifica que todas las hojas existan con los nombres correctos
2. Confirma que los IDs de Telegram sean correctos
3. Revisa los logs de n8n para errores de permisos

¡Tu sistema de gestión está listo! 🎉
