EN\~

# subnet

A zero-dependency Bash CLI tool to calculate IPv4 subnet details from CIDR notation.

## What it does

Given an IPv4 address in CIDR format (`<IP>/<CIDR>`), `subnet` outputs:

* **IP address**
* **Subnet mask**
* **Network ID**
* **Broadcast address**

It includes a clean default view and a verbose mode (`-v` / `--verbose`) that displays the step-by-step 32-bit binary representation alongside the decimal results.

## How it works

Instead of relying on external tools like `bc`, `ipcalc`, or `python`, the script performs all calculations natively using Bash 32-bit bitwise arithmetic:

1. Parses and validates the `<IP>/<CIDR>` input (`0`–`32`).
2. Converts the four IP octets into a single 32-bit integer using bit shifts (`<<`).
3. Builds the subnet mask by shifting `0xFFFFFFFF` left by `32 - CIDR` bits.
4. Computes the **Network ID** with a bitwise `AND` (`ip & mask`).
5. Computes the **Broadcast address** with a bitwise `OR` against the inverted mask (`net | ~mask`).
6. Formats the output back to dotted-decimal (and dotted 8-bit binary in verbose mode), with subtle ANSI colors enabled only in interactive terminals.

## Why it was made

Built as a lightweight, fast, and portable utility for networking practice, subnetting labs, and quick terminal lookups without installing extra packages or leaving the shell.

## Installation

Download the raw script directly into `/usr/local/bin` so it is available system-wide (without modifying `~/.zshrc` or `~/.bashrc`), and make it executable:

```bash
sudo curl -fsSL https://raw.githubusercontent.com/<TU_USUARIO>/subnet/main/subnet -o /usr/local/bin/subnet
sudo chmod +x /usr/local/bin/subnet
```

## Usage

**Default (clean output):**

```bash
subnet 192.2.1.29/25
```

```text
IP:                192.2.1.29
Subnet mask:       255.255.255.128
Network ID:        192.2.1.0
Broadcast address: 192.2.1.127
```

**Verbose mode (`-v` works before or after the IP/CIDR):**

```bash
subnet -v 192.2.1.29/25
```

```text
11000000.00000010.00000001.00011101 -> (192.2.1.29)
11111111.11111111.11111111.10000000 -> (255.255.255.128)
---------------------------------
11000000.00000010.00000001.00000000 -> (192.2.1.0 NetworkID)
11000000.00000010.00000001.01111111 -> (192.2.1.127 Broadcast)
```

---

ES\~

# subnet

Herramienta CLI en Bash sin dependencias externas para calcular datos de subredes IPv4 a partir de notación CIDR.

## ¿Qué hace?

Al pasarle una dirección IPv4 en formato CIDR (`<IP>/<CIDR>`), `subnet` devuelve:

* **Dirección IP**
* **Máscara de red**
* **Network ID**
* **Dirección de Broadcast**

Incluye una salida limpia por defecto y un modo verbose (`-v` / `--verbose`) que muestra la representación binaria de 32 bits paso a paso junto a los valores en decimal.

## ¿Cómo lo hace?

En lugar de depender de herramientas externas como `bc`, `ipcalc` o `python`, el script realiza todos los cálculos de forma nativa usando aritmética de bits de 32 bits en Bash:

1. Parsea y valida la entrada `<IP>/<CIDR>` (`0`–`32`).
2. Convierte los cuatro octetos de la IP en un único entero de 32 bits mediante desplazamientos (`<<`).
3. Genera la máscara de red desplazando `0xFFFFFFFF` a la izquierda `32 - CIDR` bits.
4. Calcula el **Network ID** aplicando un `AND` bit a bit (`ip & mask`).
5. Calcula la **dirección de Broadcast** aplicando un `OR` bit a bit con la máscara invertida (`net | ~mask`).
6. Convierte los resultados de vuelta a notación decimal punteada (y binario punteado de 8 bits en modo verbose), con colores ANSI sobrios que solo se activan en terminales interactivas.

## ¿Para qué se hizo?

Fue creada como una utilidad ligera, rápida y portable para practicar redes, resolver ejercicios de subnetting y hacer consultas rápidas desde la terminal sin instalar paquetes adicionales.

## Instalación

Descarga el archivo *raw* directamente en `/usr/local/bin` para usarlo como comando global del sistema (sin necesidad de agregar funciones a `~/.zshrc` ni `~/.bashrc`) y dale permisos de ejecución:

```bash
sudo curl -fsSL https://raw.githubusercontent.com/<TU_USUARIO>/subnet/main/subnet -o /usr/local/bin/subnet
sudo chmod +x /usr/local/bin/subnet
```

## Uso

**Modo normal (salida limpia):**

```bash
subnet 192.2.1.29/25
```

```text
IP:                192.2.1.29
Subnet mask:       255.255.255.128
Network ID:        192.2.1.0
Broadcast address: 192.2.1.127
```

**Modo verbose (`-v` funciona antes o después de la IP/CIDR):**

```bash
subnet -v 192.2.1.29/25
```

```text
11000000.00000010.00000001.00011101 -> (192.2.1.29)
11111111.11111111.11111111.10000000 -> (255.255.255.128)
---------------------------------
11000000.00000010.00000001.00000000 -> (192.2.1.0 NetworkID)
11000000.00000010.00000001.01111111 -> (192.2.1.127 Broadcast)
```