# Plan Lógica Bosses

Objetivo: Implementar encuentros de jefe (niveles 4, 7, 9 y final 10) con fases, telegráfos y recompensas claras.

## Fases Propuestas
- Fase 1: Patrón básico (sierras/cambios de plataforma) -> daño habilitado.
- Fase 2: Velocidad y nuevos obstáculos dinámicos (sierras follow, pinchos emergentes).
- Fase 3 (solo bosses 7 y 9): Ataques direccionales + áreas seguras variables.
- Fase Final (10): Ciclo combinado + aparición de fragmento tras agotar "energía".

## Sistema de Vida Boss
- Componente BossController con propiedades: `maxHealth`, `currentHealth`, `phase`, `enrage`, `onPhaseChange`, `onDefeated`.
- Daño producido por interacción (golpes ambientales / activación de mecanismos) no combate directo.

## Integración Fragmento
- Fragmento principal (`CoreFragment(isMainGoal:true)`) aparece solo tras `BossController.currentHealth <= 0`.
- Hasta entonces se muestra núcleo bloqueado (sprite diferente) en minimapa.

## Telegráfos
- Uso de un overlay Canvas (CustomPainter) para avisos (área que se llenará de sierras / salto obligatorio).
- Colores: Amarillo = aviso, Rojo = inminente.

## Pasos de Implementación
1. Crear `components/boss_controller.dart` con ciclo de fases y timer interno.
2. Añadir bossController al nivel correspondiente (`onLoad`).
3. Integrar eventos -> HUD (mostrar barra de energía opcional).
4. Spawner de obstáculos lee fase actual y actualiza patrones.
5. Cuando derrotado: genera `CoreFragment` en posición estable.
6. Minimap: dibujar boss con ícono (⚙) hasta derrota.

## Estado Minimal Viable
- Fase única + core fragment bloqueado -> derrota -> fragmento aparece.

---
Este documento sirve de guía; implementación futura se hará incremental.
