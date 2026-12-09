program ApellidoNombre;

{ P44 - Cabanas de turismo - reservas 2026
  Turno J - 17/09/2025

  Una empresa de turismo necesita un sistema para manejar las reservas de sus cabañas
  durante el año 2026.
  a)  Implementar un módulo que lea información de las reservas de las cabañas y
  retorne un vector que agrupe dichas reservas de acuerdo al nro. de cabaña. Para
  cada cabaña, las reservas deben quedar almacenadas en un árbol binario de
  búsqueda ordenado por dni de la persona que la reservó. De cada reserva se lee:
  dni del titular, día reserva, mes reserva, cantidad de días reservados y código de
  cabaña (1..20). La lectura finaliza con "cantidad de días reservados" igual a 0.
  b)  Realizar un módulo que reciba la estructura generada a) y retorne cuál es la
  cabaña que tiene más cantidad de días reservados.
  c)  Realizar un módulo que reciba la estructura generada en a), un dni D1, un dni D2 y
  retorne la cantidad de reservas realizadas entre todas las cabañas por los dni
  mayores que D1 y menores que D2. }

{ DECISIONES:
  a) "Agrupe de acuerdo al nro. de cabana" (1..20) -> vector [1..20] de arboles.
     Cada arbol es un ABB por dni con UNA reserva por nodo; si un dni se repite
     (la misma persona reservo varias veces) va a la derecha.
     Las 20 posiciones se ponen en nil ANTES de leer.
     El corte es la cantidad de dias: se lee primero.
  b) Los dias reservados NO son la clave del arbol -> en cada cabana se recorre
     el arbol COMPLETO sumando los dias. Despues, maximo comun sobre el vector
     de 20 posiciones (devuelve el numero de cabana).
  c) El dni ES la clave -> en cada arbol se cuenta con PODA.
     "Mayores que D1 y menores que D2" = SIN incluir extremos -> poda con <= y >=.
     Se suman los resultados de las 20 cabanas. }

type
  rangoCabana = 1..20;

  reserva = record
              dni: integer;
              dia: integer;
              mes: integer;
              dias: integer;
              cabana: rangoCabana;
            end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: reserva;
                HI: arbol;
                HD: arbol;
              end;

  vectorCabanas = array [rangoCabana] of arbol;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una reserva al azar. Primero la cantidad de dias, que es el corte. }
procedure leerReserva (var r: reserva);
begin
  r.dias:= random(15);                         { 0..14: puede salir el 0 }
  if (r.dias <> 0) then
  begin
    r.dni:= random(500) + 1000;                { rango chico para que se repitan }
    r.dia:= random(31) + 1;
    r.mes:= random(12) + 1;
    r.cabana:= random(20) + 1;
  end;
end;

procedure InicializarVector (var v: vectorCabanas);
var
  c: rangoCabana;
begin
  for c:= 1 to 20 do
    v[c]:= nil;
end;

{ ABB por dni, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; r: reserva);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= r;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (r.dni < a^.dato.dni) then
    InsertarArbol(a^.HI, r)
  else
    InsertarArbol(a^.HD, r);
end;

{ Suma los dias reservados de TODO el arbol (no se filtra por la clave) }
function SumarDias (a: arbol): integer;
begin
  if (a = nil) then
    SumarDias:= 0
  else
    SumarDias:= a^.dato.dias + SumarDias(a^.HI) + SumarDias(a^.HD);
end;

{ Cuenta las reservas con dni > d1 y dni < d2 (SIN incluir extremos), con poda }
function ContarEnRango (a: arbol; d1, d2: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.dni <= d1) then
    ContarEnRango:= ContarEnRango(a^.HD, d1, d2)        { muy chico (o igual): solo derecha }
  else if (a^.dato.dni >= d2) then
    ContarEnRango:= ContarEnRango(a^.HI, d1, d2)        { muy grande (o igual): solo izquierda }
  else
    ContarEnRango:= 1 + ContarEnRango(a^.HI, d1, d2) + ContarEnRango(a^.HD, d1, d2);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarReservas (var v: vectorCabanas);
var
  r: reserva;
begin
  InicializarVector(v);
  leerReserva(r);
  while (r.dias <> 0) do
  begin
    InsertarArbol(v[r.cabana], r);
    leerReserva(r);
  end;
end;

{ Inciso b }
function CabanaMasDias (v: vectorCabanas): integer;
var
  c: rangoCabana;
  total, maxDias, maxCab: integer;
begin
  maxDias:= -1;
  maxCab:= 0;
  for c:= 1 to 20 do
  begin
    total:= SumarDias(v[c]);
    if (total > maxDias) then
    begin
      maxDias:= total;
      maxCab:= c;
    end;
  end;
  CabanaMasDias:= maxCab;
end;

{ Inciso c }
function ReservasEntreDni (v: vectorCabanas; d1, d2: integer): integer;
var
  c: rangoCabana;
  cant: integer;
begin
  cant:= 0;
  for c:= 1 to 20 do
    cant:= cant + ContarEnRango(v[c], d1, d2);
  ReservasEntreDni:= cant;
end;


{ ==================== Programa principal ==================== }
var
  v: vectorCabanas;
  d1, d2, aux: integer;
begin
  randomize;

  CargarReservas(v);                                          { a }

  writeln('Cabana con mas dias reservados: ', CabanaMasDias(v));    { b }

  write('Ingrese el dni D1: ');
  readln(d1);
  write('Ingrese el dni D2: ');
  readln(d2);
  if (d1 > d2) then
  begin
    aux:= d1;
    d1:= d2;
    d2:= aux;
  end;
  writeln('Reservas de dni entre ', d1, ' y ', d2, ' (sin incluirlos): ',
          ReservasEntreDni(v, d1, d2));                       { c }
end.