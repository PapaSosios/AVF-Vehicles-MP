# AVF Vehicles MP — Migration Notes

Este mod es el contenedor de **contenido** (XML de vehículos, voxeles, scripts
per-prefab). Depende del mod **AVF Framework MP**.

Para detalles completos de la migración a Multiplayer ver
`AVF-Framework-MP/MIGRATION_NOTES.md`. Los mismos principios aplican aquí:

* `info.txt` con `version = 2`, `[noupload]` retirado, renombrado a `AVF Vehicles MP`.
* `#version 2` añadido a entry-points (`avf/scripts/*.lua`,
  `avf/prefabs/*/*.lua`, `target_tracks/*.lua`, `voxscript/*.lua`),
  stripped de archivos solo `#include`d.
* Wrappers `client.*` + `server.*` añadidos a scripts con callbacks
  top-level (`Immersive_Tank.lua`, `avf_custom.lua`, etc.).

## Estado

* Fases 0–2: implementadas.
* Fase 3 (estado replicado por `shared`): documentada en el Framework, no
  implementada aquí.

## Probar

Activar **ambos** mods en el Mod Manager (Framework + Vehicles). Probar
primero en SP sandbox, después MP solo-host, después MP con un segundo
jugador.

## Dependencia

Este mod no es funcional por sí solo. Requiere AVF Framework MP activo
porque los scripts de vehículos (`Immersive_Tank.lua`) llaman a funciones
y leen estado definidos por el Framework.
