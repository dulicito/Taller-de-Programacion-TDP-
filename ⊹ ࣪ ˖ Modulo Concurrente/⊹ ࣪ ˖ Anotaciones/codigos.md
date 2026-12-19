# Códigos que se repiten en los parciales de R-info

Recopilación de los procesos y fragmentos que aparecen una y otra vez en los parciales y finales del módulo concurrente (Taller de Programación — UNLP), sacados de las resoluciones de este repo.

Están ordenados **del más frecuente al menos frecuente**. Para cada uno: **cuándo se usa**, el **código** y qué **cuidar**.

> Convenciones: `R1..Rn` = robots trabajadores, `Rf` = fiscal/coordinador/jefe, `id` = número de robot que manda el fiscal al principio. Sin tildes ni ñ dentro del código.

---

## Índice

| # | Código | Aparece en |
|---|---|---|
| 1 | [Enviar IDs](#1-enviar-ids) | Casi todos |
| 2 | [Recibir id + dato del robot correcto](#2-recibir-id--dato-del-robot-correcto) | Casi todos |
| 3 | [Juntar todo en una esquina](#3-juntar-todo-en-una-esquina) | Casi todos |
| 4 | [Recorrer una calle o avenida](#4-recorrer-una-calle-o-avenida) | Casi todos |
| 5 | [Depositar de a uno en esquina compartida](#5-depositar-de-a-uno-en-esquina-compartida) | Muy frecuente |
| 6 | [Depositar de una sola vez](#6-depositar-de-una-sola-vez) | Frecuente |
| 7 | [Barrera con coordinador](#7-barrera-con-coordinador) | Muy frecuente |
| 8 | [Máximo en el fiscal](#8-máximo-en-el-fiscal) | Muy frecuente |
| 9 | [Ganador / perdedor con V y F](#9-ganador--perdedor-con-v-y-f) | Frecuente |
| 10 | [El primero en terminar](#10-el-primero-en-terminar) | Frecuente |
| 11 | ["Mientras seguir" en esquina compartida](#11-mientras-seguir-en-esquina-compartida) | Frecuente |
| 12 | [Esquina al azar (bloqueando)](#12-esquina-al-azar-bloqueando) | Frecuente |
| 13 | [Cliente / servidor con id + V/F](#13-cliente--servidor-con-id--vf) | Frecuente |
| 14 | [Solo una por esquina / esquina sin flor](#14-solo-una-por-esquina--esquina-sin-flor) | Frecuente |
| 15 | [Tramos y cruces](#15-tramos-y-cruces) | Frecuente en recuperatorios |
| 16 | [Passing the baton](#16-passing-the-baton) | Intermedio |
| 17 | [Rondas controladas por el fiscal](#17-rondas-controladas-por-el-fiscal) | Finales |
| 18 | [Figuras: cuadrado y escalón](#18-figuras-cuadrado-y-escalón) | Intermedio |
| 19 | [Vaciar la bolsa](#19-vaciar-la-bolsa) | Ocasional |
| 20 | [Barrera sin coordinador](#20-barrera-sin-coordinador) | Ocasional |
| 21 | [Esquinas al azar distintas](#21-esquinas-al-azar-distintas) | Ocasional |
| 22 | [Robot principal y áreas](#22-robot-principal-y-áreas) | Todos |

---

## 1. Enviar IDs

**Cuándo:** siempre que hay un fiscal/coordinador/jefe. Es lo primero que hace.

```
proceso EnviarIds
comenzar
  EnviarMensaje(1,R1)
  EnviarMensaje(2,R2)
  EnviarMensaje(3,R3)
  EnviarMensaje(4,R4)
fin
```

En el robot:

```
RecibirMensaje(id,Rf)
```

**Cuidar:** el id se manda al **nombre del robot** (`R1`), nunca a un número. Sin coordinador, el robot puede deducir su equipo con `PosAv` / `PosCa`.

---

## 2. Recibir id + dato del robot correcto

**Cuándo:** el fiscal recibe resultados de varios robots que pueden llegar en cualquier orden.

```
RecibirMensaje(id,*)
si (id = 1)
  RecibirMensaje(cant,R1)
sino
  si (id = 2)
    RecibirMensaje(cant,R2)
  sino
    si (id = 3)
      RecibirMensaje(cant,R3)
    sino
      RecibirMensaje(cant,R4)
```

El robot manda:

```
EnviarMensaje(id,Rf)
EnviarMensaje(cant,Rf)
```

**Cuidar:** el id con `*`, el dato **con el nombre del robot**: así no se mezclan datos de dos robots que mandan a la vez. Si manda dos datos, recibir los dos dentro del mismo `si`.

---

## 3. Juntar todo en una esquina

**Cuándo:** "juntar todas las flores/papeles".

```
proceso JuntarFlores(ES cant:numero)
comenzar
  mientras (HayFlorEnLaEsquina)
    tomarFlor
    cant:= cant+1
fin

proceso JuntarPapeles(ES cant:numero)
comenzar
  mientras (HayPapelEnLaEsquina)
    tomarPapel
    cant:= cant+1
fin
```

**Cuidar:** el contador es **ES** e inicializado en 0 en el robot antes de usarlo.

---

## 4. Recorrer una calle o avenida

**Cuándo:** "recorrer su avenida / calle juntando…".

```
{ avenida hacia el norte, calles 1..10, ya parado en calle 1 }
JuntarFlores(cant)          {la esquina donde ya estoy}
repetir 9                   {calles 2..10}
  mover
  JuntarFlores(cant)
```

Orientación:

```
derecha                     {este}
repetir 2                   {sur}
  derecha
repetir 3                   {oeste}
  derecha
```

**Cuidar:** pasos = destino − posición. `Iniciar` deja mirando al norte; `Pos` **no** cambia la orientación. Si el robot arranca **fuera** del recorrido (una esquina antes), el `repetir` es de N y no hace falta procesar la primera aparte.

---

## 5. Depositar de a uno en esquina compartida

**Cuándo:** "depositar de a una", depósito usado por varios robots.

```
proceso DepositarDeAUna(E cant:numero; E av:numero; E ca:numero)
comenzar
  repetir cant
    BloquearEsquina(50,50)     {bloquear ANTES de ir}
    Pos(50,50)
    depositarFlor
    Pos(av,ca)                 {salir}
    LiberarEsquina(50,50)      {liberar DESPUES de salir}
fin
```

**Cuidar:** el bloqueo va **dentro** del `repetir` (uno por objeto). `av,ca` = esquina a la que vuelve (inicio o fin de su recorrido).

---

## 6. Depositar de una sola vez

**Cuándo:** "depositar todo junto / de una sola vez".

```
proceso DepositarDeUnaVez(E cant:numero)
variables
  av,ca:numero
comenzar
  av:= PosAv
  ca:= PosCa
  BloquearEsquina(100,100)     {un solo bloqueo para todo}
  Pos(100,100)
  repetir cant
    depositarPapel
  Pos(av,ca)
  LiberarEsquina(100,100)
fin
```

**Cuidar:** el `repetir` va **dentro** del bloqueo. Si la esquina la usa **un solo** robot, no se bloquea.

---

## 7. Barrera con coordinador

**Cuándo:** "comienzan simultáneamente", "cuando todos terminaron la etapa".

Fiscal:

```
proceso Barrera
variables
  id:numero
comenzar
  repetir 4                    {espero a todos}
    RecibirMensaje(id,*)
  EnviarMensaje(V,R1)          {largan todos a la vez}
  EnviarMensaje(V,R2)
  EnviarMensaje(V,R3)
  EnviarMensaje(V,R4)
fin
```

Robot:

```
EnviarMensaje(id,Rf)           {termine / estoy listo}
RecibirMensaje(ok,Rf)          {largada}
```

**Cuidar:** el fiscal espera **los N** avisos antes de mandar. Si hay dos etapas, la barrera se repite. A veces el mismo `EnviarIds` sirve de largada.

---

## 8. Máximo en el fiscal

**Cuándo:** "informar el robot que más juntó".

```
proceso CalcularMaximo(ES idMax:numero)
variables
  id,cant,max:numero
comenzar
  max:= -1
  repetir 3
    RecibirMensaje(id,*)
    si (id = 1)
      RecibirMensaje(cant,R1)
    sino
      si (id = 2)
        RecibirMensaje(cant,R2)
      sino
        RecibirMensaje(cant,R3)
    si (cant > max)
      max:= cant
      idMax:= id
fin
```

En el fiscal: `CalcularMaximo(idMax)` y después `Informar(idMax)`.

**Cuidar:** `max` arranca en **-1** (así un robot con 0 también puede ser máximo). Con `>` en un empate queda el primero. **Dos máximos** (papeles y flores) = dos variables `max` y dos `idMax`, comparados por separado.

---

## 9. Ganador / perdedor con V y F

**Cuándo:** "el ganador/perdedor debe…", "solo el que más juntó…".

Fiscal:

```
proceso AvisarResultado(E ganador:numero)
comenzar
  si (ganador = 1)
    EnviarMensaje(V,R1)
    EnviarMensaje(F,R2)
  sino
    EnviarMensaje(V,R2)
    EnviarMensaje(F,R1)
fin
```

Robot:

```
RecibirMensaje(gane,Rf)
si (gane)
  ...                          {lo que hace el ganador}
si ~(gane)
  ...                          {lo que hace el perdedor}
```

**Cuidar:** **todos** reciben respuesta (si no, el perdedor queda esperando para siempre). Con más robots: V al ganador, F al resto.

---

## 10. El primero en terminar

**Cuándo:** "el primer robot que termina es el ganador".

Fiscal:

```
RecibirMensaje(ganador,*)      {el primero que llega}
Informar(ganador)
repetir N-1                    {los demas avisos, para no dejar mensajes}
  RecibirMensaje(id,*)
```

Si terminar = depositar en una esquina compartida, el robot avisa **antes de liberar**:

```
BloquearEsquina(18,13)
Pos(18,13)
depositarFlor
Pos(avIni,caIni)
EnviarMensaje(id,Rf)           {aviso ANTES de liberar: el primero gana}
LiberarEsquina(18,13)
```

**Cuidar:** si avisa después de liberar, otro puede entrar, depositar y avisar antes → ganador mal informado.

---

## 11. "Mientras seguir" en esquina compartida

**Cuándo:** "tomar de a uno hasta que se acaben" en una esquina que usan varios.

```
proceso JuntarDeAUna(E a:numero; E c:numero; E avIni:numero; E caIni:numero; ES cant:numero)
variables
  seguir:boolean
comenzar
  seguir:= V
  mientras (seguir)
    BloquearEsquina(a,c)
    Pos(a,c)
    si (HayPapelEnLaEsquina)   {pregunto ADENTRO, con la esquina bloqueada}
      tomarPapel
      cant:= cant+1
    sino
      seguir:= F
    Pos(avIni,caIni)
    LiberarEsquina(a,c)
fin
```

**Cuidar:** **no** usar `mientras (HayPapelEnLaEsquina)` desde afuera: pregunta por la esquina donde está parado, y aunque preguntara antes de bloquear, otro podría llevarse el último.

---

## 12. Esquina al azar (bloqueando)

**Cuándo:** "ir a una esquina al azar del área compartida".

```
Random(a,1,20)
Random(c,1,20)
BloquearEsquina(a,c)           {a otro le puede tocar la misma}
Pos(a,c)
mientras (HayFlorEnLaEsquina)
  tomarFlor
  cant:= cant+1
Pos(avIni,caIni)
LiberarEsquina(a,c)
```

**Cuidar:** `Random(variable,min,max)` es un **proceso**, no una función. Si en esa etapa nadie más puede estar en el área, no hace falta bloquear.

---

## 13. Cliente / servidor con id + V/F

**Cuándo:** "cada robot le pide al servidor…" y el servidor no sabe cuántos pedidos van a llegar.

Cliente (pedir):

```
ok:= V
EnviarMensaje(id,Rs)           {id + V = pido}
EnviarMensaje(ok,Rs)
RecibirMensaje(a,Rs)           {respuesta solo para mi}
RecibirMensaje(c,Rs)
```

Cliente (terminar):

```
ok:= F
EnviarMensaje(id,Rs)           {id + F = termine}
EnviarMensaje(ok,Rs)
```

Servidor:

```
proceso Atender
variables
  id,terminados:numero
  pide:boolean
comenzar
  terminados:= 0
  mientras (terminados < 3)
    RecibirMensaje(id,*)
    si (id = 1)
      RecibirMensaje(pide,R1)
    sino
      si (id = 2)
        RecibirMensaje(pide,R2)
      sino
        RecibirMensaje(pide,R3)
    si (pide)
      EnviarEsquina(id)        {responde SOLO al que pidio}
    sino
      terminados:= terminados+1
fin
```

**Cuidar:** un solo `mientras` para los dos tipos de mensaje (pedido y terminé). El cliente **no** recibe nada que no pidió.

---

## 14. Solo una por esquina / esquina sin flor

**Cuándo:** "juntar solo una flor por esquina (si hubiera)".

```
si (HayFlorEnLaEsquina)
  tomarFlor
  cant:= cant+1
```

**Cuándo:** "depositar una flor en cada esquina **sin** flor".

```
proceso SembrarFlor(ES cant:numero)
comenzar
  si ~(HayFlorEnLaEsquina)
    depositarFlor
    cant:= cant+1
fin
```

**Cuidar:** "solo una" = `si`, **no** `mientras`.

---

## 15. Tramos y cruces

**Cuándo:** dos robots se cruzan (uno por calle, otro por avenida) en esquinas compartidas.

```
proceso Tramo(E pasos:numero; ES cant:numero)
comenzar
  repetir pasos
    JuntarFlores(cant)
    mover
fin

proceso CruceV(ES cant:numero)
{ subiendo: esta en la esquina anterior al cruce }
comenzar
  JuntarFlores(cant)
  BloquearEsquina(PosAv,PosCa+1)  {bloquear ANTES de entrar}
  mover
  JuntarFlores(cant)
  mover
  LiberarEsquina(PosAv,PosCa-1)   {liberar DESPUES de salir}
fin
```

Para un cruce horizontal: `PosAv+1` al bloquear y `PosAv-1` al liberar.

**Cuidar:** el tramo llega hasta **C−1** (la esquina anterior al cruce). Pasos del tramo = destino − posición actual. La última esquina del recorrido se procesa aparte.

---

## 16. Passing the baton

**Cuándo:** "cuando termina, deja lo juntado y le avisa al compañero, que continúa".

Robot A (entrega):

```
repetir cant
  depositarFlor
Pos(PosAv,21)                  {SALE de la esquina ANTES de avisar}
EnviarMensaje(V,RB)
```

Robot B (continúa) — para **maximizar la concurrencia** espera solo antes de lo que necesita:

```
repetir 9                      {hace su parte mientras A trabaja}
  mover
  JuntarFlores(cant)
RecibirMensaje(ok,*)           {recien aca espera a A}
mover                          {esquina donde A dejo las flores}
JuntarFlores(cant)
```

**Cuidar:** si B espera al principio, funciona pero **pierde concurrencia**. Si A avisa sin salir, B entra a una esquina ocupada.

---

## 17. Rondas controladas por el fiscal

**Cuándo:** "el juego continúa hasta que…", con un fiscal que decide cuándo termina.

Fiscal:

```
seguir:= V
mientras (seguir)
  EnviarMensaje(V,R1)          {otra ronda}
  EnviarMensaje(V,R2)
  ...                          {mandar datos de la ronda}
  RecibirInformes(c1,c2)
  si ((c1 = 2) | (c2 = 2))
    seguir:= F
EnviarMensaje(F,R1)            {fin del juego}
EnviarMensaje(F,R2)
```

Robot:

```
RecibirMensaje(seguir,Rf)
mientras (seguir)
  ...                          {jugar la ronda e informar}
  RecibirMensaje(seguir,Rf)
```

**Cuidar:** el F final es lo que saca a los robots del `mientras`.

---

## 18. Figuras: cuadrado y escalón

**Cuadrado** (empieza y termina en la esquina inferior izquierda mirando al norte):

```
proceso Cuadrado(E lado:numero; ES cant:numero)
comenzar
  repetir 4
    repetir lado
      JuntarFlores(cant)
      mover
    derecha
fin
```

**Escalón** (sube `alto`, avanza `ancho`, termina mirando al norte):

```
proceso Izquierda
comenzar
  repetir 3
    derecha
fin

proceso Escalon(E alto:numero; E ancho:numero; ES cant:numero)
comenzar
  repetir alto
    mover
    JuntarPapeles(cant)
  derecha
  repetir ancho
    mover
    JuntarPapeles(cant)
  Izquierda
fin
```

**Cuidar:** el tamaño suele mandarlo el fiscal (`Random(tam,1,6)` y `EnviarMensaje(tam,R1)`). Las áreas tienen que cubrir el **tamaño máximo** posible.

---

## 19. Vaciar la bolsa

**Cuándo:** "vaciar sus bolsas", "depositar todo lo que tiene".

```
proceso VaciarBolsa
comenzar
  mientras (HayFlorEnLaBolsa)
    depositarFlor
  mientras (HayPapelEnLaBolsa)
    depositarPapel
fin
```

---

## 20. Barrera sin coordinador

**Cuándo:** "simultáneamente" pero **no** hay fiscal. Cada robot avisa a los otros N−1 y espera N−1 mensajes.

```
{ robot 1 de 3 }
EnviarMensaje(V,R2)
EnviarMensaje(V,R3)
repetir 2
  RecibirMensaje(ok,*)
```

**Cuidar:** cada robot manda a **todos menos a sí mismo**. Con ids, se usa un `si` para no mandarse a sí mismo.

---

## 21. Esquinas al azar distintas

**Cuándo:** "una esquina al azar distinta para cada uno".

```
Random(a1,1,5)
Random(c1,1,5)
Random(a2,1,5)
Random(c2,1,5)
mientras ((a1 = a2) & (c1 = c2))   {misma esquina -> sorteo otra}
  Random(a2,1,5)
  Random(c2,1,5)
```

**Cuidar:** es la misma esquina solo si coinciden avenida **y** calle → `&`.

---

## 22. Robot principal y áreas

```
areas
  areaF: AreaP(1,1,1,1)
  calle1: AreaP(1,2,20,2)
  deposito: AreaPC(10,10,10,10)

robots
  robot Trabajador
  variables
    id,avIni,caIni,cant:numero
  comenzar
    avIni:= PosAv
    caIni:= PosCa
    cant:= 0
    RecibirMensaje(id,Rf)
    ...
  fin

variables
  Rf: Fiscal
  R1: Trabajador
  R2: Trabajador

comenzar
  AsignarArea(Rf,areaF)
  AsignarArea(R1,calle1)
  AsignarArea(R1,deposito)
  AsignarArea(R2,deposito)
  Iniciar(Rf,1,1)
  Iniciar(R1,1,2)
  ...
fin
```

**Cuidar:** `AreaP` = 1 robot, `AreaPC` = varios pero no todos, `AreaC` = todos. Disjuntas, números chicos primero, cubren el peor caso. Cada robot tiene `AsignarArea` de **todas** las áreas que pisa. El archivo termina con `fin`.