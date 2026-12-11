# Examen Final — Ataque de Phishing y Mitigación con FortiGate

**Estudiante:** Mario de León · **Matrícula:** 20250682
**Materia:** Seguridad de Redes · **Maestro:** Jonathan Rondón

## 🎥 Video de la demostración
**▶ https://youtu.be/pNmREQ4IREo**

En el video se demuestra, en vivo y de principio a fin: el direccionamiento y la conectividad base, la publicación de una copia (clon) de un portal de inicio de sesión, la captura de credenciales de prueba, la evidencia del ataque, la mitigación en el FortiGate y la comprobación del bloqueo.

---

## 1. Propósito del laboratorio

Demostrar, en un **entorno de laboratorio aislado** (PNETLab), cómo un atacante puede engañar a un usuario publicando una **copia de un portal interno** para robar sus credenciales, y cómo **mitigar** ese ataque desde un **FortiGate** mediante filtrado de URL y DNS, además de publicar el portal legítimo con **HTTPS**.

> ⚠️ Todo el ataque se realiza **únicamente** dentro del laboratorio aislado, contra equipos y cuentas de **prueba** creadas por el autor.

---

## 2. Topología

![Topología](images/topologia.png)

| Equipo | Rol | Interfaz principal |
|--------|-----|--------------------|
| **FGT-0682** | FortiGate (enrutamiento y mitigación) | port1 (troncal), port2 |
| **SW-0682** | Switch L2 con VLANs | e0/0, e0/1, e0/2 (troncal) |
| **PC-0682** | Víctima (usuario) | e0 → SW e0/0 (VLAN 82) |
| **KALI-0682** | Atacante | e0 → SW e0/1 (VLAN 68) |
| **WINADMIN-0682** | Administración del FortiGate (GUI) | e0 → port2 |

El FortiGate actúa como enrutador entre VLANs (*router-on-a-stick*) sobre `port1`, de modo que **todo el tráfico entre la víctima y el atacante lo atraviesa** y puede ser inspeccionado y filtrado.

---

## 3. Direccionamiento IP (basado en la matrícula 0682)

De la matrícula `0682` se derivan los terceros octetos: usuarios **.82**, atacante **.68**, servidores **.6**.

| Segmento | Red | Interfaz FortiGate | Host |
|----------|-----|--------------------|------|
| Usuarios (víctima) | `172.16.82.0/24` | port1.82 = `172.16.82.1` | PC-0682 `172.16.82.10` |
| Atacante | `172.16.68.0/24` | port1.68 = `172.16.68.1` | KALI-0682 `172.16.68.20` |
| Servidores / Admin | `172.16.6.0/24` | port2 = `172.16.6.1` | WINADMIN-0682 `172.16.6.10` |

| Dominio | Resuelve a | Protocolo |
|---------|-----------|-----------|
| `portal.0682.lab` (legítimo) | `172.16.82.10` | **HTTPS** |
| `portal-0682.lab` / `172.16.68.20` (falso) | `172.16.68.20` | HTTP |

**Conectividad base comprobada antes del ataque:**

![Conectividad](images/conectividad.png)

---

## 4. El ataque (phishing)

El atacante publica en `172.16.68.20` una **copia del portal interno** (`scripts/index.html`) servida por un captador de credenciales en Python (`scripts/harvester.py`). Cuando la víctima escribe sus credenciales, estas se **registran en texto claro** y la víctima es redirigida al portal real para no levantar sospechas.

**Antes — la víctima accede al sitio falso** (nótese `HTTP`, "Not secure" y el dominio con guion):

![Antes: sitio falso accesible](images/antes.png)

**Ataque — credenciales de prueba capturadas en vivo** en el atacante:

![Ataque: credenciales capturadas](images/ataque.png)

### Diferencias con el portal legítimo
| Aspecto | Portal legítimo | Clon falso |
|---------|-----------------|------------|
| Protocolo | **HTTPS** (candado) | **HTTP** ("No seguro") |
| Dominio | `portal.0682.lab` (punto) | `portal-0682.lab` / IP (guion) |
| Credenciales en la red | Cifradas con TLS | Texto claro (capturables) |
| Formulario | Envía al servidor interno | Envía al atacante (`/login`) |
| Ortografía | "Inicie **sesión**" | "Inicie **seción**" |

Portal legítimo publicado con **HTTPS** (`scripts/portal_real_server.py`):

![Portal legítimo HTTPS](images/portal-real.png)

---

## 5. La mitigación (FortiGate)

Se aplican dos controles sobre la política que lleva el tráfico hacia el atacante, y se publica el portal legítimo con HTTPS.

- **Filtro de URL (Web Filter `WF-Block-Phish`):** inspecciona el HTTP que cruza el FortiGate y **bloquea** el acceso a `172.16.68.20` y `portal-0682.lab`. Impide cargar el clon y lo registra.
- **Filtro DNS (`DNS-Block-Fake`):** **impide la resolución** del dominio falso `portal-0682.lab`, cortando el ataque antes de conectarse.
- **Portal legítimo con HTTPS:** cifrado con TLS (candado), para que el usuario pueda verificar que está en el sitio real.

Políticas de firewall y perfil Web Filter aplicados:

![Políticas de firewall](images/politicas-firewall.png)
![Web Filter aplicado](images/mitigacion-webfilter.png)

**Después — al repetir la visita, el sitio falso queda BLOQUEADO:**

![Después: sitio falso bloqueado](images/despues.png)

---

## 6. Estructura del repositorio

```
.
├── README.md                     # Esta documentación
├── configs/
│   ├── FGT-0682.conf             # Running-config del FortiGate (interfaces, políticas, Web/DNS Filter)
│   └── SW-0682.conf              # Running-config del switch (VLANs y troncal)
├── scripts/
│   ├── index.html                # Página clon (sitio falso)
│   ├── harvester.py              # Captador de credenciales (atacante)
│   ├── portal_real.html          # Portal legítimo
│   ├── portal_real_server.py     # Servidor HTTPS del portal legítimo
│   ├── generar-cert.sh           # Genera el certificado TLS autofirmado
│   └── configurar-red-kali.sh    # Configuración de red persistente de los Kali
└── images/                       # Capturas del video (antes, ataque, después, etc.)
```

---

## 7. Conclusión

El laboratorio demuestra el ciclo completo: un clon de portal interno engaña al usuario y captura sus credenciales en texto claro; el FortiGate, mediante filtrado de URL y DNS, **neutraliza** el sitio falso y registra el intento, mientras el portal legítimo permanece disponible de forma segura con HTTPS. La defensa combina control técnico (firewall) y verificación del usuario (HTTPS + dominio correcto).
