# El Jordán — Capítulo 1 (RPG 2D Top-Down)

RPG 2D de aventura estilo Zelda desarrollado en **Godot 4.8-stable** (GDScript, renderer **Compatibility**), exportado a **Web sin threads** y publicado en GitHub Pages.

- **Jugar en línea:** https://gabrielwitt.github.io/el-jordan-rpg/
- **Arquitectura y plan por etapas:** ver [AGENTS.md](./AGENTS.md)

## Etapa 1 (actual — en revisión)
- Movimiento top-down con teclado (`WASD` / Flechas) y controles táctiles en pantalla.
- 1 NPC (**Explorador**) con diálogo bilingüe **Español / Inglés** (`E` / `Espacio` / `Enter` o botón táctil `E`).
- Cambio rápido de idioma (`ES | EN` en pantalla o tecla `L`).
- 1 enemigo (**Patrullero de Jericó**) que patrulla, detecta al jugador, persigue e inflige daño con retroceso y sistema de vida (3 corazones / 6 HP).

## Regenerar arte placeholder
```bash
python3 tools/generate_assets.py
```
