program ApellidoNombre;

{ P30 - Alquiler de autos por cantidad de dias
  Turno I - 13/09/2024

  Una empresa de alquiler de autos desea procesar la información de sus alquileres.
  a)  Implementar un módulo que lea información de los alquileres y retorne un vector
  que agrupe los alquileres de acuerdo a la cantidad de días de alquiler. Para cada
  cantidad de días, los alquileres deben almacenarse en un árbol binario de
  búsqueda ordenado por número de chasis del auto. De cada alquiler se lee: dni del
  cliente, número de chasis y cantidad de días (de 1 a 7). La lectura finaliza con el
  número de chasis 0.
  b)  Implementar un módulo que reciba la estructura generada en a) y un dni D. Este
  módulo debe retornar la cantidad de alquileres realizados por el dni D.
  c)  Implementar un módulo que reciba la estructura generada en a), un día D y dos
  números de chasis N1 y N2. Este módulo debe retornar la cantidad de alquileres
  realizados en el día D, para los chasis entre N1 y N2 (ambos incluidos). }

{ DECISIONES:
  a) "Agrupe de acuerdo a la cantidad de dias" (1..7) -> vector [1..7] de
     arboles. Cada arbol es un ABB por numero de chasis con UN alquiler por
     nodo; los chasis repetidos van a la derecha. Las 7 posiciones en nil
     ANTES de leer. El corte es chasis = 0: se lee primero.
  b) El dni NO es la clave ni el indice -> recorrido COMPLETO de los 7 arboles
     contando los alquileres de ese dni.
  c) El "dia D" es la cantidad de dias de alquiler (lo unico que hay en el
     enunciado con dias): elige directamente la posicion v[D] del vector.
     El chasis ES la clave de ese arbol y el rango INCLUYE los extremos
     -> poda con < y >. }

type
  rangoDias = 1..7;

  alquiler = record
               dni: integer;
               chasis: integer;
               dias: rangoDias;
             end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: alquiler;
                HI: arbol;
                HD: arbol;
              end;

  vectorDias = array [rangoDias] of arbol;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un alquiler al azar. Primero el chasis, que es el corte. }
procedure leerAlquiler (var al: alquiler);
begin
  al.chasis:= random(500);                     { 0..499: puede salir el 0 }
  if (al.chasis <> 0) then
  begin
    al.dni:= random(100) + 1;                  { rango chico para que se repitan }
    al.dias:= random(7) + 1;
  end;
end;

procedure InicializarVector (var v: vectorDias);
var
  d: rangoDias;
begin
  for d:= 1 to 7 do
    v[d]:= nil;
end;

{ ABB por chasis, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; al: alquiler);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= al;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (al.chasis < a^.dato.chasis) then
    InsertarArbol(a^.HI, al)
  else
    InsertarArbol(a^.HD, al);
end;

{ Recorrido COMPLETO: cuenta los alquileres de un dni (el dni no es la clave) }
function ContarDni (a: arbol; dni: integer): integer;
begin
  if (a = nil) then
    ContarDni:= 0
  else if (a^.dato.dni = dni) then
    ContarDni:= 1 + ContarDni(a^.HI, dni) + ContarDni(a^.HD, dni)
  else
    ContarDni:= ContarDni(a^.HI, dni) + ContarDni(a^.HD, dni);
end;

{ Cuenta los chasis entre n1 y n2 (INCLUIDOS), con poda }
function ContarEnRango (a: arbol; n1, n2: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.chasis < n1) then
    ContarEnRango:= ContarEnRango(a^.HD, n1, n2)        { muy chico: solo derecha }
  else if (a^.dato.chasis > n2) then
    ContarEnRango:= ContarEnRango(a^.HI, n1, n2)        { muy grande: solo izquierda }
  else
    ContarEnRango:= 1 + ContarEnRango(a^.HI, n1, n2) + ContarEnRango(a^.HD, n1, n2);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarAlquileres (var v: vectorDias);
var
  al: alquiler;
begin
  InicializarVector(v);
  leerAlquiler(al);
  while (al.chasis <> 0) do
  begin
    InsertarArbol(v[al.dias], al);
    leerAlquiler(al);
  end;
end;

{ Inciso b }
function AlquileresDni (v: vectorDias; dni: integer): integer;
var
  d: rangoDias;
  cant: integer;
begin
  cant:= 0;
  for d:= 1 to 7 do
    cant:= cant + ContarDni(v[d], dni);
  AlquileresDni:= cant;
end;

{ Inciso c }
function AlquileresDiaRango (v: vectorDias; dia: rangoDias; n1, n2: integer): integer;
begin
  AlquileresDiaRango:= ContarEnRango(v[dia], n1, n2);
end;


{ ==================== Programa principal ==================== }
var
  v: vectorDias;
  dni, dia, n1, n2, aux: integer;
begin
  randomize;

  CargarAlquileres(v);                                        { a }

  write('Ingrese un dni: ');
  readln(dni);
  writeln('Alquileres del dni ', dni, ': ', AlquileresDni(v, dni));   { b }

  write('Ingrese una cantidad de dias (1..7): ');
  readln(dia);
  write('Ingrese el chasis N1: ');
  readln(n1);
  write('Ingrese el chasis N2: ');
  readln(n2);
  if (n1 > n2) then
  begin
    aux:= n1;
    n1:= n2;
    n2:= aux;
  end;
  writeln('Alquileres de ', dia, ' dias con chasis entre ', n1, ' y ', n2,
          ' (incluidos): ', AlquileresDiaRango(v, dia, n1, n2));      { c }
end.