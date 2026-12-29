# LINUX / Diario: laboratorio 01 | secop-shell-pipeline

## Punto de partida

Escribí un script en Bash, [`traer_datos.sh`](traer_datos.sh), que consulta la API de [datos.gov.co](https://www.datos.gov.co) (Socrata) con `curl`, trae 5 registros y los muestra con formato usando `jq`.

Con el primer boceto funcionando, me concentré en dos cosas: proteger el token de la API y hacer que los errores fueran fáciles de identificar.

## Decisiones y aprendizajes

### 1. Sacar el token del código

Moví `SOCRATA_APP_TOKEN` a un archivo `.env`, que está en `.gitignore` y por lo tanto no se sube al repositorio. Como referencia dejé `.env.example`, que muestra qué variable hay que definir sin revelar su valor.

### 2. Controlar los errores comunes

Identifiqué errores comunes que conviene controlar para encontrar rápido la causa de un fallo:

- el archivo `.env` no existe;
- no tengo permiso para leerlo;
- `SOCRATA_APP_TOKEN` no está definido o está vacío.

Para esto creé una función sencilla, `error`, que imprime el mensaje en la consola (por `stderr`) y termina con código de salida 1.

### 3. Limitar el alcance del token

Si cargo el `.env` directamente en el script, el token queda disponible durante el resto de la ejecución. Para evitarlo, hago el `source` y la petición dentro de una subshell, `$( ... )`: la variable solo existe ahí y desaparece cuando la subshell termina.

### 4. Evitar que el token se vea en `ps aux`

Descubrí que, si paso el token directamente en el header de `curl`, queda visible como argumento del proceso para quien ejecute `ps aux`:

```bash
curl -H "X-App-Token: $SOCRATA_APP_TOKEN" "$url"
```

La solución fue usar `-H @archivo`, que le indica a `curl` que lea los headers desde un archivo. Con `-` como nombre de archivo, los lee de la entrada estándar, así que puedo enviarlos por una tubería:

```bash
printf 'X-App-Token: %s\n' "$SOCRATA_APP_TOKEN" |
    curl -H @- "$url"
```

Así, en `ps aux` solo aparece `-H @-`. El `printf` tampoco expone el token, porque es un comando interno de Bash y no crea un proceso con sus propios argumentos.

## Alternativa que consideré

Guardar todos los headers en un archivo, uno por línea, y pasarlo con `-H @NOMBRE_DEL_ARCHIVO`. Ya no harían falta la tubería, el `source` ni la subshell, pero ese archivo contendría el token y también tendría que quedar fuera de Git.
