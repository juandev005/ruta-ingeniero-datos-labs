# Pipeline diario de SECOP (shell/systemd y powershells)

Pipeline en Bash que descarga datos de contratación pública de Colombia (SECOP II), los limpia con `awk` y `jq`, y se ejecuta a diario con un timer de systemd.

Es un laboratorio para practicar procesamiento de texto, idempotencia y automatización en Linux.

## Flujo

```text
datos.gov.co → descarga (curl) → data_raw → limpieza (awk/jq) → data_clean
                        ↑
              secop-download.timer (diario)
```

## Estructura
`Por definir`

## Requisitos

- Linux con systemd
- Bash, `curl` y `jq`
- `gawk` 5.3 o superior, por la opción `--csv`

## Datos

- **Fuente:** SECOP II, Contratos Electrónicos, en [datos.gov.co](https://www.datos.gov.co)
- **ID del dataset:** `jbjy-vk9h`
- **Endpoint:** `https://www.datos.gov.co/resource/jbjy-vk9h.csv`

La API limita las filas por consulta. Usa `$limit` y `$offset` para paginar.

