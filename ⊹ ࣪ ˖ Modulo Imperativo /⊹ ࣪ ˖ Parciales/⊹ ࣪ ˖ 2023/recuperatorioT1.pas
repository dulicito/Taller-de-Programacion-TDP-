program ApellidoNombre;

{ P10 - Partidas de dinero a las 24 provincias
  Recuperatorio - Tema 1 - 04/12/2023

  La oficina de presupuesto nacional está analizando las partidas de dinero enviadas a
  las 24 provincias en los últimos años.
  1.-  Realice un módulo que lea la información de las partidas de dinero y las almacene
  en una estructura de datos eficiente para la búsqueda por año. De cada partida se
  lee el mes y año, código de provincia (entre 1 y 24) y monto enviado a dicha
  provincia en ese mes y año. La información, para cada año, debe quedar
  almacenada de manera ordenada ascendentemente por mes. La información se
  ingresa sin ningún orden. La lectura finaliza cuando se lee la partida enviada a la
  provincia 24 en el mes 12 y año 2022. Se sugiere utilizar el módulo leerAtencion()
  [sic].
  2.-  Realice un módulo que reciba la estructura de datos generada en el inciso 1 y
  retorne una nueva estructura de datos que contenga, para cada provincia, la
  cantidad total de partidas recibidas y el monto total.
  3.-  Realice un módulo recursivo que reciba la estructura generada en el inciso 2 y
  retorne el código de la provincia con mayor cantidad de partidas recibidas.
  4.-  Realice un módulo que reciba la estructura de datos generada en 1, dos años y un
  mes, y retorne la cantidad total de partidas enviadas a las distintas provincias en
  el mes entre dichos años. }

{ DECISIONES:
  1. "Eficiente para la busqueda por anio" -> ABB por anio con UN nodo por anio
     y la lista de sus partidas (arbol de listas). "Para cada anio, ordenada
     ascendentemente por mes" -> cada lista con insertar ordenado por mes.
     En la lista no se repite el anio (ya esta en el nodo).
     El corte es compuesto (provincia 24, mes 12, anio 2022) -> funcion EsCorte.
     Se asume que la partida de corte NO se procesa.
  2. "Para cada provincia" (1..24) -> vector [1..24] de registros (cantidad,
     monto total), en 0. Se pide por provincia y el arbol esta ordenado por
     anio -> recorrido COMPLETO del arbol y de cada lista.
  3. RECURSIVO sobre el vector (por posicion 1..24). El maximo se lleva en dos
     parametros var (cantidad y provincia) y una funcion del inciso devuelve
     solo el codigo de provincia.
  4. El anio ES la clave -> poda. "Entre dichos anios": se toman los extremos
     INCLUIDOS -> poda con < y >. Cada lista esta ORDENADA por mes: se
     saltean los meses menores, se cuentan los iguales y se corta. }

type
  rangoMes  = 1..12;
  rangoProv = 1..24;

  { Lo que se lee }
  partida = record
              mes: rangoMes;
              anio: integer;
              prov: rangoProv;
              monto: real;
            end;

  { Lo que se guarda en la lista (sin el anio) }
  detalle = record
              mes: rangoMes;
              prov: rangoProv;
              monto: real;
            end;

  lista = ^nodoLista;
  nodoLista = record
                dato: detalle;
                sig: lista;
              end;

  infoAnio = record
               anio: integer;
               partidas: lista;
             end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoAnio;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso 2 }
  acumulado = record
                cant: integer;
                total: real;
              end;

  vectorProv = array [rangoProv] of acumulado;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una partida al azar }
procedure leerPartida (var p: partida);
begin
  p.mes:= random(12) + 1;
  p.anio:= random(8) + 2015;                   { 2015..2022 }
  p.prov:= random(24) + 1;
  p.monto:= random(100000) + 1000;
end;

{ Condicion de corte compuesta }
function EsCorte (p: partida): boolean;
begin
  EsCorte:= (p.prov = 24) and (p.mes = 12) and (p.anio = 2022);
end;

{ Inserta en la lista manteniendo el orden ascendente por mes }
procedure InsertarOrdenado (var L: lista; d: detalle);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= d;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.mes < d.mes) do
  begin
    ant:= act;
    act:= act^.sig;
  end;
  if (ant = nil) then
    L:= nuevo                                  { va primero }
  else
    ant^.sig:= nuevo;                          { va entre ant y act }
  nuevo^.sig:= act;
end;

{ Arbol de listas por anio: si el anio existe, inserta ordenado en su lista;
  si no existe, crea el nodo con la lista vacia }
procedure InsertarArbol (var a: arbol; anio: integer; d: detalle);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.anio:= anio;
    a^.dato.partidas:= nil;
    InsertarOrdenado(a^.dato.partidas, d);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (anio = a^.dato.anio) then
    InsertarOrdenado(a^.dato.partidas, d)
  else if (anio < a^.dato.anio) then
    InsertarArbol(a^.HI, anio, d)
  else
    InsertarArbol(a^.HD, anio, d);
end;

procedure InicializarVector (var v: vectorProv);
var
  i: rangoProv;
begin
  for i:= 1 to 24 do
  begin
    v[i].cant:= 0;
    v[i].total:= 0;
  end;
end;

{ Suma en el vector cada partida de la lista (cantidad y monto por provincia) }
procedure AcumularLista (L: lista; var v: vectorProv);
begin
  while (L <> nil) do
  begin
    v[L^.dato.prov].cant:= v[L^.dato.prov].cant + 1;
    v[L^.dato.prov].total:= v[L^.dato.prov].total + L^.dato.monto;
    L:= L^.sig;
  end;
end;

{ Recorrido COMPLETO del arbol (se pide por provincia, no por anio) }
procedure AcumularArbol (a: arbol; var v: vectorProv);
begin
  if (a <> nil) then
  begin
    AcumularArbol(a^.HI, v);
    AcumularLista(a^.dato.partidas, v);
    AcumularArbol(a^.HD, v);
  end;
end;

{ RECURSIVO sobre el vector: desde la posicion pos hasta 24,
  actualiza el maximo (cantidad y provincia) }
procedure MaximoRecursivo (v: vectorProv; pos: integer; var maxCant, maxProv: integer);
begin
  if (pos <= 24) then
  begin
    if (v[pos].cant > maxCant) then
    begin
      maxCant:= v[pos].cant;
      maxProv:= pos;
    end;
    MaximoRecursivo(v, pos + 1, maxCant, maxProv);
  end;
end;

{ Lista ORDENADA por mes: saltea los menores, cuenta los iguales y corta }
function ContarMes (L: lista; m: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) and (L^.dato.mes < m) do
    L:= L^.sig;
  while (L <> nil) and (L^.dato.mes = m) do
  begin
    cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarMes:= cant;
end;

{ Anios entre anio1 y anio2 (INCLUIDOS), con poda; en cada uno cuenta el mes }
function ContarEnRango (a: arbol; anio1, anio2, m: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.anio < anio1) then
    ContarEnRango:= ContarEnRango(a^.HD, anio1, anio2, m)       { muy chico: solo derecha }
  else if (a^.dato.anio > anio2) then
    ContarEnRango:= ContarEnRango(a^.HI, anio1, anio2, m)       { muy grande: solo izquierda }
  else
    ContarEnRango:= ContarMes(a^.dato.partidas, m)
                    + ContarEnRango(a^.HI, anio1, anio2, m)
                    + ContarEnRango(a^.HD, anio1, anio2, m);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso 1 }
procedure CargarPartidas (var a: arbol);
var
  p: partida;
  d: detalle;
begin
  a:= nil;
  leerPartida(p);
  while not EsCorte(p) do
  begin
    d.mes:= p.mes;
    d.prov:= p.prov;
    d.monto:= p.monto;
    InsertarArbol(a, p.anio, d);
    leerPartida(p);
  end;
end;

{ Inciso 2 }
procedure GenerarVector (a: arbol; var v: vectorProv);
begin
  InicializarVector(v);
  AcumularArbol(a, v);
end;

{ Inciso 3 }
function ProvinciaMasPartidas (v: vectorProv): integer;
var
  maxCant, maxProv: integer;
begin
  maxCant:= -1;
  maxProv:= 0;
  MaximoRecursivo(v, 1, maxCant, maxProv);
  ProvinciaMasPartidas:= maxProv;
end;

{ Inciso 4 }
function PartidasEnRango (a: arbol; anio1, anio2, m: integer): integer;
begin
  PartidasEnRango:= ContarEnRango(a, anio1, anio2, m);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorProv;
  anio1, anio2, aux, mes: integer;
begin
  randomize;

  CargarPartidas(a);                                              { 1 }

  GenerarVector(a, v);                                            { 2 }

  writeln('Provincia con mas partidas: ', ProvinciaMasPartidas(v));   { 3 }

  write('Ingrese el primer anio: ');
  readln(anio1);
  write('Ingrese el segundo anio: ');
  readln(anio2);
  if (anio1 > anio2) then
  begin
    aux:= anio1;
    anio1:= anio2;
    anio2:= aux;
  end;
  write('Ingrese el mes: ');
  readln(mes);
  writeln('Partidas del mes ', mes, ' entre ', anio1, ' y ', anio2, ': ',
          PartidasEnRango(a, anio1, anio2, mes));                 { 4 }
end.