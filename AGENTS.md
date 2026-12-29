# AGENTS.md — Arquitectura de *El Jordán* (Capítulo 1)

RPG 2D top-down estilo aventura clásica (tipo Zelda), desarrollado en **Godot 4.8-stable**, **GDScript** y renderer **Compatibility (`gl_compatibility`)**, exportado a **Web sin threads** para GitHub Pages.

> **Alcance:** SOLO **Capítulo 1: "El Jordán" (Josué 1–4)**.
> **Regla bíblica estricta:** respetar el orden narrativo de Josué 1–4. Las **12 piedras** conmemorativas provienen del **cruce en seco del río Jordán** (Josué 4), **después** de infiltrarse en Jericó y ayudar a Rahab (Josué 2) y cruzar el río (Josué 3).

---

## 1. Decisiones técnicas clave

| Aspecto | Valor |
| --- | --- |
| Motor | Godot `4.8-stable` (GDScript) |
| Renderer | `gl_compatibility` (WebGL 2.0, compatible con móviles y navegadores) |
| Exportación Web | `variant/thread_support=false` (sin `SharedArrayBuffer` ni headers COOP/COEP, apto para GitHub Pages) |
| Resolución base | `640×360` (16:9), `stretch/mode="canvas_items"`, `default_texture_filter=0` (Nearest) |
| Tamaño de tile | `32×32` px en mundo (pixel-art 16×16 escalado 2× de forma nítida) |
| Idiomas | Español (`es`, por defecto) e Inglés (`en`) con cambio en caliente |
| Controles | Teclado (`WASD`/Flechas, `E`/`Espacio`/`Enter`, `L` idioma) + Controles táctiles en pantalla |
| Arte | Placeholders pixel-art propios generados determinísticamente por `tools/generate_assets.py` |
| Despliegue | GitHub Actions → GitHub Pages (`main`) |

---

## 2. Estructura del repositorio

```text
el-jordan-rpg/
├── AGENTS.md                        # Este documento
├── README.md                        # Descripción y enlace jugable
├── project.godot                    # Configuración Godot 4.8 (gl_compatibility)
├── export_presets.cfg               # Preset Web sin threads (index.html)
├── icon.png                         # Icono del proyecto / favicon Web
├── .github/
│   └── workflows/
│       └── deploy.yml               # Export headless 4.8-stable + GitHub Pages
├── tools/
│   └── generate_assets.py           # Generador determinístico de arte pixel-art PNG
├── assets/
│   └── sprites/                     # Sprites, tiles, props e iconos generados
├── autoload/
│   └── locale.gd                    # Autoload `GameLocale` (ES/EN, señal locale_changed)
├── scenes/
│   ├── world/
│   │   └── jordan_camp.tscn         # Mapa Etapa 1: Campamento frente al Jordán
│   ├── entities/
│   │   ├── player.tscn              # Jugador (CharacterBody2D, movimiento, vida, hurt)
│   │   ├── npc.tscn                 # NPC interactuable (diálogo bilingüe)
│   │   └── enemy_patrol.tscn        # Enemigo patrullero (patrulla, persecución, daño)
│   └── ui/
│       ├── hud.tscn                 # HUD: corazones, botón ES/EN, objetivo, banner respawn
│       ├── dialogue_box.tscn        # Cuadro de diálogo bilingüe con avance por teclado/toque
│       └── touch_controls.tscn      # VirtualJoystick dinámico nativo + botón acción (CanvasLayer)
└── scripts/
    ├── world/
    │   └── jordan_camp.gd           # Inicialización del mapa, colisiones, prop/river fx
    ├── entities/
    │   ├── player.gd                # Movimiento analógico 360° (teclado + VirtualJoystick), vida
    │   ├── npc.gd                   # Detección de cercanía, prompt, disparo de diálogo
    │   └── enemy_patrol.gd          # FSM simple: PATROL -> CHASE -> RETURN
    └── ui/
        ├── hud.gd                   # Sincroniza vida, idioma y avisos
        ├── dialogue_box.gd          # Muestra líneas traducidas y emite diálogo terminado
        └── touch_controls.gd        # VirtualJoystick dinámico + multitouch + áreas seguras (oculto en escritorio)
```

---

## 3. Convenciones de código y escenas

1. **Sin `uid://` hardcodeados en `.tscn` hechos a mano:** usar siempre rutas `res://...` para que Godot 4.8 importe limpio en CI.
2. **GDScript tipado:** preferir tipos estáticos (`var speed: float = 118.0`, `-> void`).
3. **Separación de capas de física (Collision Layers):**
   - Capa 1 (`1`): Mundo / paredes / agua / árboles / obstáculos.
   - Capa 2 (`2`): Jugador (`Player`).
   - Capa 3 (`4`): Enemigos (`Enemy`).
   - Capa 4 (`8`): NPCs / zonas de interacción (`Interactable`).
   - *(Reservado Etapa 2+)* Capa 5 (`16`): Hitboxes de ataque del jugador.
   - *(Reservado Etapa 4+)* Capa 6 (`32`): Pasajes ocultos revelados por el **Cinturón de la Verdad**.
4. **Internacionalización (`GameLocale`):** ningún texto visible al jugador va hardcodeado en scripts de UI o diálogo; todo usa claves en `autoload/locale.gd` (`es` y `en`). Al ampliar en Etapa 2+, migrar o estructurar claves por sección (`camp_*`, `jericho_*`, `rahab_*`, `jordan_*`, `boss_*`, `item_*`).
5. **Compatibilidad Web sin threads:**
   - Prohibido usar `Thread` o APIs que exijan `SharedArrayBuffer`.
   - Guardado futuro en `user://save.json` (respaldado por IndexedDB en Web), comprobando `OS.is_userfs_persistent()`.
   - Nunca escribir en `res://` en tiempo de ejecución.

---

## 4. Orden narrativo bíblico del Capítulo 1 (Josué 1–4)

| Paso | Referencia | Estado / Etapa | Descripción |
| --- | --- | --- | --- |
| 1 | Josué 1 | Etapa 1 (actual) | Campamento de Israel frente al río Jordán. El jugador habla con el **Explorador** (NPC) y evita/enfrenta a un **Patrullero de Jericó**. |
| 2 | Josué 2 | Etapa 2 | Misión **Infiltrarse en Jericó**: entrar sigilosamente/combatiendo a la ciudad y encontrar a **Rahab**. |
| 3 | Josué 2 | Etapa 2 | Misión **Ayudar a Rahab**: proteger/asistir a Rahab y pactar la señal del cordón de grana. |
| 4 | Josué 3 | Etapa 3 | **Cruce del Jordán**: las aguas se detienen; se abre el lecho seco del río. |
| 5 | Josué 4 | Etapa 3 | Misión **Recoger 12 piedras**: recolectar las 12 piedras del lecho seco del Jordán para el memorial. |
| 6 | Ficticio | Etapa 3 | **Jefe — Capitán de la Patrulla**: combate con patrones telegrafiados defendiendo la salida del cruce/camino. |
| 7 | Recompensa | Etapa 4 | **Cinturón de la Verdad**: ítem clave que revela pasajes ocultos en el mapa. |

---

## 5. Plan de etapas

- **Etapa 1 (Entregada para aprobación):**
  - Scaffold Godot 4.8 (`gl_compatibility`), `AGENTS.md`, `export_presets.cfg` sin threads, CI GitHub Pages.
  - Movimiento 8 direcciones con colisiones y animación.
  - 1 NPC con diálogo bilingüe ES/EN (`Explorador`).
  - 1 Enemigo patrullero (`Patrullero de Jericó`) con detección, persecución, daño y knockback.
  - Vida del jugador (3 corazones / 6 HP), invulnerabilidad y reaparición.
  - Controles de teclado y controles táctiles en pantalla.
- **Etapa 2:** Ataque cuerpo a cuerpo, hitboxes/hurtboxes, más enemigos, mapa de Jericó, misiones *Infiltrarse en Jericó* y *Ayudar a Rahab*.
- **Etapa 3:** Evento del cruce del Jordán, recolección de las **12 piedras** en el lecho seco, jefe ficticio **Capitán de la Patrulla**.
- **Etapa 4:** **Cinturón de la Verdad** y pasajes ocultos, inventario completo, sistema de guardado/carga (`user://save.json`), pulido visual y efectos de sonido.

---

## 6. Compilación y despliegue

- **Assets pixel-art:** `python3 tools/generate_assets.py` (requiere Pillow).
- **CI (`.github/workflows/deploy.yml`):**
  1. Descarga Godot `4.8-stable` Linux y sus plantillas de exportación oficiales `4.8-stable`.
  2. Ejecuta `godot --headless --import --path .`.
  3. Exporta `godot --headless --path . --export-release "Web" build/web/index.html`.
  4. Publica `build/web/` en GitHub Pages con `actions/deploy-pages@v4`.
