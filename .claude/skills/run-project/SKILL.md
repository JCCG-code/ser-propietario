---
name: run-project
description: Arranca la app «Ser propietario» en local (http://localhost:3001). Usar cuando el usuario pida ejecutar, arrancar o levantar el proyecto.
---

# run-project

1. Mira si ya está en marcha: `netstat -ano | grep -E ':3001 .*LISTEN'`. Si lo está, di la URL y termina.
2. **Docker primero — no te lo saltes.** Sin Docker no hay PostgreSQL y `pnpm dev` falla. Comprueba `docker info >/dev/null 2>&1`. Si falla, abre Docker Desktop tú mismo:

   ```powershell
   Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
   ```

   y espera a que el engine esté listo (`for i in $(seq 1 60); do docker info >/dev/null 2>&1 && break; sleep 3; done`, hasta ~3 min). Si no arranca, díselo al usuario y para.
3. Arranca en segundo plano (Bash con `run_in_background: true`), desde la raíz del proyecto:

   ```bash
   pnpm dev --port 3001
   ```

   `pnpm dev` levanta PostgreSQL (puerto 5433) y aplica migraciones.
4. Espera a que responda con otro Bash en segundo plano: `until [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:3001)" = "200" ]; do sleep 2; done` (mientras Nuxt compila responde 503). Si antes llega el aviso de que `pnpm dev` terminó con error, lee su salida, para la espera (TaskStop) y cuéntale al usuario el motivo. Si responde, da la URL: http://localhost:3001

Para pararlo: TaskStop sobre la tarea; la base de datos con `pnpm db:stop`.
