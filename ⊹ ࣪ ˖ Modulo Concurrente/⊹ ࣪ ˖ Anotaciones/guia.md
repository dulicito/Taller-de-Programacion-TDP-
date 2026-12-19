# Cómo resolver un parcial de R-info (Taller de Programación — Concurrente)

Guía para encarar cualquier enunciado de parcial o final del módulo concurrente.
Seguir los pasos **en orden**: primero se piensa, después se escribe código.


importante1: para aprobar se debe tener bien el pasaje de mensajes y memoria compartida,se puede defender el parcial si se tiene bien esto, caso contrario no se puede defender el parcial, y no, no vas a desaprobar por poner mal las areas.

importante2: no confiar en el entorno, guardar por las dudas en un .txt 
---

## Índice

1. [Plan de tiempo (1 hora)](#1-plan-de-tiempo-1-hora)
2. [Leer el enunciado: las 4 preguntas](#2-leer-el-enunciado-las-4-preguntas)
3. [Identificar el modelo](#3-identificar-el-modelo)
4. [Tabla "si dice → entonces"](#4-tabla-si-dice--entonces)
5. [Áreas](#5-áreas)
6. [Bloqueos](#6-bloqueos)
7. [Mensajes e IDs](#7-mensajes-e-ids)
8. [Recorridos y tramos](#8-recorridos-y-tramos)
9. [Condiciones: `&`, `|` y `~`](#9-condiciones---y-)
10. [Plantillas](#10-plantillas)
11. [Errores más comunes](#11-errores-más-comunes)
12. [Checklist antes de entregar](#12-checklist-antes-de-entregar)

---

## 1. Plan de tiempo (1 hora)

| Minutos | Qué hacer |
|---|---|
| 0 – 10 | Leer el enunciado **dos veces**. Subrayar números, esquinas y verbos ("de a uno", "simultáneamente", "el primero"). Responder las 4 preguntas. |
| 10 – 15 | Elegir el modelo y escribir el **pseudocódigo** de cada tipo de robot (3–6 líneas cada uno). |
| 15 – 20 | Escribir `areas`, `variables` y el bloque principal (`AsignarArea` + `Iniciar`). Es lo más mecánico y suma puntos seguros. |
| 20 – 45 | Escribir los procesos y los robots. |
| 45 – 55 | Revisar con el checklist (sección 12). |
| 55 – 60 | Compilar, corregir errores de sintaxis, guardar. |

> **Prioridad si falta tiempo:** que el programa **compile** y que la **sincronización** (bloqueos y mensajes) esté bien. Un recorrido con un paso de menos resta poco; un deadlock o un `tomarFlor` sin flor resta mucho.

---

## 2. Leer el enunciado: las 4 preguntas

Antes de escribir una línea, responder:

| # | Pregunta | Qué define |
|---|---|---|
| 1 | **¿Quién manda datos a quién?** (esquinas, tamaños, tareas, turnos) | Si hay coordinador/fiscal/jefe y qué mensajes salen de él. |
| 2 | **¿Quién espera a quién?** ("simultáneamente", "una vez que", "cuando todos terminan") | Si hay **barrera** o **passing the baton**. |
| 3 | **¿Qué esquinas comparten varios robots?** | Qué se **bloquea** y qué áreas son `AreaPC` / `AreaC`. |
| 4 | **¿Qué se informa al final y quién lo informa?** | Máximos, ganadores, totales → qué datos viajan al final (id + dato). |

---

## 3. Identificar el modelo

| Modelo | Cómo se reconoce en el enunciado | Esquema |
|---|---|---|
| **Master/slave (jefe–trabajadores)** | "el jefe/fiscal le indica a cada robot…", "el jefe informa el máximo" | Jefe manda IDs y datos → trabajadores hacen → mandan id + resultado → jefe calcula. |
| **Cliente/servidor** | "cada robot le pide al servidor…", "el servidor le entrega…" | Cliente manda id + pedido → servidor atiende al que pidió → responde **a ese** robot. Fin con V/F o contador de terminados. |
| **Productor/consumidor** | "uno deja, otro junta", "depósito/base compartida" | Productor deposita (bloqueando) y avisa → consumidor recibe aviso y retira. |
| **Passing the baton** | "cuando termina, le avisa al siguiente", "el vertical deja y el horizontal sigue" | Robot A termina su parte → avisa a B → B continúa. Solo se espera donde hace falta. |
| **Barrera** | "comienzan simultáneamente", "cuando todos terminan la etapa" | **Con coordinador:** todos avisan al fiscal, el fiscal espera N y manda V a todos. **Sin coordinador:** cada uno avisa a los otros N−1 y espera N−1 mensajes. |

Muchos parciales **combinan** modelos (ej.: barrera + máximo + V/F al ganador).

---

## 4. Tabla "si dice → entonces"

| Si el enunciado dice… | Entonces… |
|---|---|
| "simultáneamente", "al mismo tiempo" | **Barrera**: todos avisan, el fiscal espera N y manda V a todos. |
| "una vez que X terminó", "luego de que" | Mensaje de aviso (barrera o passing the baton). |
| "de a una", "de a uno", "uno por vez" | **Un bloqueo por objeto** (bloquear–ir–hacer–salir–liberar dentro del `repetir`). |
| "de una sola vez", "todo junto" | **Un solo bloqueo** para todos los objetos. |
| "solo una por esquina (si hubiera)" | `si (HayFlorEnLaEsquina)` + **un** `tomarFlor`. |
| "todas las flores de la esquina" | `mientras (HayFlorEnLaEsquina)`. |
| "en cada esquina **sin** flor" | `si ~(HayFlorEnLaEsquina)`. |
| "hasta que se acaben", "mientras haya" en esquina compartida | Patrón **`mientras seguir`** preguntando ADENTRO con la esquina bloqueada. |
| "el primero en terminar", "el ganador" | El primer id que recibe el fiscal; avisar **antes de liberar** si el orden depende de una esquina compartida. |
| "el que más juntó" | Máximo en el fiscal: recibe id + cantidad de cada robot. |
| "el perdedor/ganador debe…" | Fiscal manda **V al ganador y F a los demás** (todos reciben respuesta y terminan). |
| "esquina al azar" | `Random(a,min,max)` y `Random(c,min,max)`; bloquear si otro robot puede sortear la misma. |
| "maximizar la concurrencia" | Mandar datos de entrada al principio, bloquear solo lo compartido, esperar solo justo antes de lo que se necesita. |

---

## 5. Áreas

| Tipo | Cuándo |
|---|---|
| `AreaP` | La usa **un solo** robot. |
| `AreaPC` | La usan **más de uno pero no todos**. |
| `AreaC` | La usan **todos** los robots (incluido el fiscal si se mueve ahí). |

Reglas:

- Las áreas **no se superponen** (son disjuntas).
- Cubren el **peor caso**: toda esquina que un robot pueda pisar (incluido su inicio y las esquinas al azar).
- Coordenadas con los **números chicos primero**: `AreaP(35,1,49,8)`, no `(49,1,35,8)`.
- Si una esquina la usan varios (depósito, cruce, fuente), va **en su propia área** de una sola esquina.
- El fiscal que no se mueve solo necesita su esquina de inicio.
- Nombres de área que **no choquen** con tipos de robot ni palabras reservadas (no usar `areas`, ni `fiscal` si `Fiscal` es un tipo).

---

## 6. Bloqueos

Orden **siempre**:

```
BloquearEsquina(a,c)     {ANTES de entrar}
Pos(a,c)
...hacer algo...
Pos(avVuelta,caVuelta)   {SALIR}
LiberarEsquina(a,c)      {DESPUES de salir}
```

- Bloquear **solo** lo que pueden usar dos robots al mismo tiempo. Bloquear de más resta concurrencia.
- No tener **dos esquinas bloqueadas a la vez** sin necesidad (riesgo de deadlock).
- Si dos robots **nunca** coinciden por cómo se sincronizan con mensajes (ej.: passing the baton), no hace falta bloquear.
- En esquina compartida, preguntar `Hay...` **adentro y con la esquina bloqueada**.

---

## 7. Mensajes e IDs

- **IDs siempre** cuando hay coordinador: el fiscal manda `1..N` a cada robot al principio (`EnviarIds`).
- Cuando el fiscal recibe de varios: primero el **id con `*`**, después los datos **de ese robot**:

```
RecibirMensaje(id,*)
si (id = 1)
  RecibirMensaje(dato,R1)
sino
  si (id = 2)
    RecibirMensaje(dato,R2)
  ...
```

- Si a un mismo receptor le llegan **dos tipos de mensaje** (pedido y "terminé"): mandar **id + V/F** y usar un solo `mientras terminados < N`.
- **Cada `EnviarMensaje` tiene su `RecibirMensaje`.** Contarlos: mensajes de más dejan basura, mensajes de menos dejan robots esperando para siempre.
- Al final, **todos** los robots que esperan algo deben recibir respuesta (V/F), incluso los perdedores.
- No se puede mandar un mensaje a un número: `EnviarMensaje(x,id)` está mal; va el nombre del robot (`R1`).

---

## 8. Recorridos y tramos

- `Iniciar` deja al robot mirando al **norte**. `Pos` **no cambia** la orientación.
- Girar: `derecha` (este), `repetir 2 derecha` (sur), `repetir 3 derecha` (oeste).
- **Pasos = destino − posición actual.**
- Si el robot ya está parado en la primera esquina del recorrido, **procesarla antes** del `repetir` (y el `repetir` es de N−1).
- Antes de un **cruce/esquina compartida** en C: caminar hasta C−1, después bloquear y entrar.
- Al final del recorrido: no hacer un `mover` de más (sale de la ciudad o del área).
- **Volver a la esquina de inicio**: guardar `avIni:= PosAv` y `caIni:= PosCa` al empezar.

---

## 9. Condiciones: `&`, `|` y `~`

Antes de elegir el operador, preguntarse:

> **¿Alcanza con que se cumpla una sola condición, o se tienen que cumplir las dos?**

| Quiero decir | Se escribe |
|---|---|
| "las dos a la vez" | `(A) & (B)` |
| "cualquiera de las dos" | `(A) \| (B)` |
| "que no pase A" | `~(A)` |
| "parar cuando pase A **o** B" | `mientras ~(A) & ~(B)` (sigo mientras **no** pase ninguna) |
| "misma esquina" | `(a1 = a2) & (c1 = c2)` |
| "terminó alguno" | `(enc1 = 2) \| (enc2 = 2)` |

- Siempre con **paréntesis** alrededor de cada parte.
- Operadores de R-info: `&`, `|`, `~`, `=`, asignación `:=`. **No** `&&`, `||`, `!`, `==`.

---

## 10. Plantillas

### Barrera con coordinador

```
{ fiscal }
repetir N
  RecibirMensaje(id,*)
EnviarMensaje(V,R1)
EnviarMensaje(V,R2)
...

{ robot }
EnviarMensaje(id,Rf)       {termine / estoy listo}
RecibirMensaje(ok,Rf)      {largada}
```

### "Mientras seguir" en esquina compartida

```
seguir:= V
mientras (seguir)
  BloquearEsquina(a,c)
  Pos(a,c)
  si (HayFlorEnLaEsquina)
    tomarFlor
    cant:= cant+1
  sino
    seguir:= F
  Pos(avIni,caIni)
  LiberarEsquina(a,c)
```

### Depositar de a uno

```
repetir cant
  BloquearEsquina(x,y)
  Pos(x,y)
  depositarFlor
  Pos(avIni,caIni)
  LiberarEsquina(x,y)
```

### Máximo en el fiscal

```
max:= -1
repetir N
  RecibirMensaje(id,*)
  si (id = 1)
    RecibirMensaje(cant,R1)
  sino
    ...
  si (cant > max)
    max:= cant
    idMax:= id
Informar(idMax)
```

### Ganador con V/F

```
{ fiscal }
si (idMax = 1)
  EnviarMensaje(V,R1)
sino
  EnviarMensaje(F,R1)
...

{ robot }
RecibirMensaje(gane,Rf)
si (gane)
  ...
```

### Esqueleto del programa

```
programa apellido_nombre
procesos
  proceso ...
areas
  ...
robots
  robot Tipo
  variables
    ...
  comenzar
    ...
  fin
variables
  Rf: Fiscal
  R1: Tipo
  ...
comenzar
  AsignarArea(R1,...)
  ...
  Iniciar(R1,av,ca)
  ...
fin
```

---

## 11. Errores más comunes

| Error | Consecuencia | Cómo evitarlo |
|---|---|---|
| Confundir `&` con `\|` | Bucles que no terminan o terminan antes. | Hacer la pregunta de la sección 9. |
| Mensajes de más / de menos | Robots colgados o mensajes mezclados. | Contar cada Enviar con su Recibir. |
| Liberar antes de salir de la esquina | Dos robots en la misma esquina. | Pos de salida **antes** de `LiberarEsquina`. |
| Preguntar `Hay...` antes de bloquear | `tomarFlor` sin flor (error). | Preguntar adentro, con la esquina bloqueada. |
| No mandar V/F a los perdedores | Quedan esperando para siempre. | Todo robot que espera recibe respuesta. |
| Olvidar la primera o la última esquina | Recorrido incompleto. | Pasos = destino − posición; procesar la esquina donde ya está. |
| `mover` de más al final | El robot sale de la ciudad/área. | Contar los pasos. |
| Áreas superpuestas o al revés | No compila. | Disjuntas y con números chicos primero. |
| Nombres repetidos o mal escritos (`r1` vs `R1`) | No compila. | Usar los mismos nombres en todo el programa. |
| Variables sin declarar, `=` en vez de `:=` | No compila. | Revisar cada proceso y robot. |
| Recibir algo que nadie pidió | Deadlock. | Cliente/servidor: el servidor responde solo al que pidió. |
| Usar `mientras` cuando dice "solo una" | Toma de más. | "Solo una (si hubiera)" = `si` + un `tomar`. |

---

## 12. Checklist antes de entregar

- [ ] ¿Respondí las **4 preguntas** y elegí el **modelo**?
- [ ] ¿El fiscal manda **IDs** y recibe **id + dato**?
- [ ] ¿Cada **`EnviarMensaje`** tiene su **`RecibirMensaje`**? ¿Todos los robots terminan?
- [ ] ¿Toda esquina **compartida** está **bloqueada** (o sincronizada por mensajes)?
- [ ] ¿**Bloqueo antes de entrar y libero después de salir**?
- [ ] ¿Bloqueo **solo lo necesario** (máxima concurrencia)?
- [ ] ¿Los recorridos tienen la **cantidad correcta de pasos** y procesan **primera y última** esquina?
- [ ] ¿Revisé cada **`&` / `|` / `~`**?
- [ ] ¿Las **áreas** son disjuntas, cubren el peor caso y tienen el tipo correcto (`AreaP` / `AreaPC` / `AreaC`)?
- [ ] ¿Cada robot tiene **`AsignarArea`** de todas las áreas que pisa y su **`Iniciar`**?
- [ ] ¿El programa termina con **`fin`**? ¿Compila?