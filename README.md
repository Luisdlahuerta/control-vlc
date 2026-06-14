# Control VLC 🎵 (Widget flotante)
### Firma: Luisdlahuerta

Una barrita pequeña y siempre visible para controlar VLC sin abrir su ventana: play/pausa, siguiente/anterior, avance/retroceso de 10s, volumen y un display con scroll que muestra lo que estás reproduciendo. Movible con el ratón, y se puede girar a vertical para colocarla en un lateral de la pantalla.

## Archivos
- `vlc-control.ps1` → el widget
- `Control VLC.bat` → lanzador manual del widget
- `Control VLC Silencioso.vbs` → lanzador silencioso del widget (recomendado, ideal para inicio automático)
- `Abrir VLC (con control).vbs` → lanzador de VLC con la interfaz de control activada

---

## ⚙️ PASO 1: Activar la interfaz de control en VLC

Este widget habla con VLC a través de su "interfaz web", que viene integrada pero está apagada por defecto.

### ⚠️ Importante: usa el lanzador, no el menú de preferencias

En algunas versiones de VLC, activar la interfaz web desde **Herramientas → Preferencias** (poniendo "Interfaz Lua" en `http`) **no se guarda correctamente** y VLC sigue sin abrir el puerto 8080. Si te pasa esto, usa este método alternativo, que es 100% fiable:

**Usa el archivo `Abrir VLC (con control).vbs`** que viene en esta carpeta:
1. Cierra VLC completamente (revisa que no quede en la bandeja del sistema, junto al reloj).
2. Doble clic en **`Abrir VLC (con control).vbs`**.
3. Se abrirá VLC normalmente, pero esta vez con la interfaz web activada en `http://127.0.0.1:8080` y contraseña `vlcremoto`.
4. A partir de ahora, abre VLC siempre con este lanzador (en vez del icono normal de VLC) para que el widget pueda controlarlo.

> Si VLC está instalado en una ruta distinta a `C:\Program Files\VideoLAN\VLC\vlc.exe` o `C:\Program Files (x86)\VideoLAN\VLC\vlc.exe`, edita la línea `rutaVLC` dentro de `Abrir VLC (con control).vbs` con el Bloc de notas y pon la ruta correcta.

### Alternativa: por menú de preferencias (si te funciona)

1. Abre VLC.
2. Ve a **Herramientas → Preferencias** (o `Ctrl+P`).
3. Abajo a la izquierda, marca **"Todas"** (para ver las opciones avanzadas).
4. En el árbol de la izquierda, ve a **Interfaz → Interfaces principales → Lua**.
5. En **"Interfaz Lua"**, escribe: `http`
6. En **"Contraseña"** (bajo Lua HTTP), escribe: `vlcremoto`
7. Pulsa **Guardar** y **reinicia VLC**.
8. Comprueba abriendo `http://127.0.0.1:8080` en el navegador — si pide usuario/contraseña, funcionó. Si dice "conexión rechazada", usa el método del `.vbs` en su lugar.

---

## ▶️ PASO 2: Usar el widget

1. Abre VLC y pon algo en reproducción.
2. Doble clic en `Control VLC.bat` (o el `.vbs` para que no aparezca ninguna ventana).
3. Aparecerá una barrita pegada a la esquina inferior derecha, encima de la barra de tareas.

### Controles
| Botón | Función |
|---|---|
| ⏮ | Pista anterior |
| ⏪ | Retroceder 10 segundos |
| ⏯ / ▶ / ⏸ | Reproducir / Pausar |
| ⏩ | Avanzar 10 segundos |
| ⏭ | Pista siguiente |
| Barra deslizante | Volumen |
| ↻ | Girar el widget a vertical / horizontal |

### Mover el widget
Haz clic y arrastra en cualquier parte vacía de la barrita (no sobre un botón) para moverla a donde quieras. Funciona como cualquier ventana de Windows.

### Modo vertical
Pulsa el botón **↻** para girar el widget 90° y colocarlo pegado a un lateral de la pantalla. Pulsa otra vez para volver a horizontal.

### Cerrar el widget
Clic derecho en cualquier parte vacía de la barrita.

---

## ⚙️ Hacer que arranque solo con Windows 11

1. Pulsa `Win + R`, escribe `shell:startup` y Enter.
2. Copia ahí `Control VLC Silencioso.vbs` (deja `vlc-control.ps1` en la misma carpeta donde esté ese `.vbs`).
3. Listo: al encender el PC aparecerá el widget automáticamente (aunque conviene que VLC también esté en tu lista de inicio, o ábrelo manualmente — el widget se conectará en cuanto VLC esté abierto con la interfaz web activa).

> Importante: `Control VLC Silencioso.vbs` y `vlc-control.ps1` deben estar siempre **en la misma carpeta**.

---

## ⚙️ Hacer que VLC y el widget arranquen solos con Windows 11

1. Pulsa `Win + R`, escribe `shell:startup` y pulsa Enter. Se abrirá la carpeta de inicio.
2. Copia ahí **ambos** archivos:
   - `Abrir VLC (con control).vbs`
   - `Control VLC Silencioso.vbs`
3. **Importante**: `vlc-control.ps1` debe seguir estando en la misma carpeta donde tengas `Control VLC Silencioso.vbs` (no hace falta moverlo, basta con copiar los `.vbs` a `shell:startup` — Windows recordará la ruta original donde está `vlc-control.ps1`, ya que el `.vbs` busca el script en su propia carpeta... pero si copias el `.vbs` a otra carpeta, déjalo junto a una copia de `vlc-control.ps1` también).

   👉 Forma más simple y segura: en vez de copiar archivos sueltos, **crea accesos directos**:
   - Clic derecho sobre `Abrir VLC (con control).vbs` → "Crear acceso directo".
   - Clic derecho sobre `Control VLC Silencioso.vbs` → "Crear acceso directo".
   - Mueve esos 2 **accesos directos** (no los archivos originales) a la carpeta `shell:startup`.
   - Así los archivos originales se quedan donde están, y los accesos directos simplemente apuntan a ellos.

4. Reinicia el PC para comprobar: VLC se abrirá (puede aparecer minimizado o en segundo plano un instante) con la interfaz activada, y unos segundos después aparecerá el widget de control.

> Nota: como VLC tarda un par de segundos en arrancar la interfaz web, es normal que el widget muestre "VLC no detectado" durante 2-3 segundos al inicio — luego se conecta solo.

### Desactivar el autoarranque
Abre `shell:startup` y borra los 2 accesos directos (no afecta a los archivos originales del programa).

---



- **Tamaño**: cambia `Height="70" Width="380"` en el XAML al inicio de `vlc-control.ps1` (~10cm de ancho a resolución estándar ≈ 380px).
- **Posición inicial**: edita las líneas `$window.Left` y `$window.Top`.
- **Color/transparencia**: cambia `Background="#E6202020"` (los 2 primeros dígitos hex son la opacidad).
- **Velocidad del scroll del título**: cambia `$global:scrollOffset -= 2` (número más alto = más rápido) y `$timer.Interval`.
- **Contraseña de VLC**: si la cambiaste en VLC, cámbiala también en `$vlcPass` dentro del script.

## Solución de problemas
- **"VLC no detectado"**: asegúrate de que VLC está abierto, la interfaz web está activada (Paso 1) y que pusiste la misma contraseña en ambos sitios.
- El widget funciona aunque VLC esté minimizado o en segundo plano — esa es justo la idea.
- Si tienes varias instancias de VLC abiertas, el widget controlará la primera que detecte.
