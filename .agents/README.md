# Sistema de agentes LEAF ERP v12 (estándar de calidad para colaboradores)

Esta carpeta es la **fuente de verdad** de las reglas y agentes de **LEAF ERP v12**. Antigravity las carga
automáticamente (`.agents/rules/*.md` y `.agents/skills/*/SKILL.md`) al abrir el repositorio.

## Qué contiene
- `rules/00-orchestrator-global-rule.md`: reglas globales, 5 niveles arquitectónicos y compuertas para ERPNext v12.
- `rules/model-router-strategist.md` y `rules/subscription-quota-guardian.md`: asignación de modelos y ahorro de cuota.
- `rules/*.md`: agentes especialistas (contabilidad/SAR, mapeo ERPNext v12, pruebas, seguridad, Docker, Git, etc.).
- `skills/leaf-qa-guardian/`: skill de auditoría QA para LEAF ERP v12 y `leaf_develop`.

## Cómo usarlos (obligatorio para colaboradores)
1. Abre tu editor/Antigravity **en la raíz de un repositorio que contenga `.agents/`**.
   Antigravity solo busca `.agents/` desde la carpeta de trabajo hasta la raíz del repositorio git **actual**.
2. Los repositorios de apps (`frappe`, `erpnext`, `leaf_develop`) son repositorios **independientes**:
   si abres solo una app, NO verás los agentes de `frappe_docker`.
   Cópialos con:
   ```bash
   scripts/sync-leaf-agents.sh /ruta/al/repositorio-de-la-app
   ```
   y haz commit de `.agents/` en esa app (el archivo `.agents/LEAF_AGENTS_VERSION` registra la versión copiada).
3. No edites las copias: cualquier cambio de reglas se hace en `Grintsys/frappe_docker/.agents` y se vuelve a sincronizar.

## Comprobación rápida
Pide a tu IA: "Lista los archivos de `.agents/rules/` que ves". Deben aparecer los 18 archivos de reglas.
Si no los ve, no se están aplicando las reglas de Grintsys.
