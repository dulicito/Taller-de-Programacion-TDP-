program ApellidoNombre;

{ Practica Arboles - Ejercicio 4 - Alquiler de bicicletas

  4. Una empresa de alquiler de bicicletas desea procesar la información de los alquileres
  realizados durante un mes. De cada alquiler se conoce: código de bicicleta, número de
  cliente, día del alquiler, cantidad de horas alquiladas e importe abonado. La lectura de los
  alquileres finaliza cuando se ingresa el código de bicicleta 0.
  Implementar un programa que invoque a los siguientes módulos y compruebe el correcto
  funcionamiento del mismo.
  a. Un módulo que lea los alquileres y genere dos estructuras de datos, ambas eficientes
  para la búsqueda por código de bicicleta:
  i. En la primera estructura, cada alquiler debe almacenarse en un nodo diferente del
  árbol. Si se ingresa nuevamente un alquiler para una bicicleta cuyo código ya se
  encuentra en el árbol, el nuevo alquiler deberá insertarse a la derecha.
  ii. En la segunda estructura, cada nodo debe contener un código de bicicleta una sola
  vez y una lista con todos los alquileres realizados para dicha bicicleta.
  Nota: Prestar especial atención a los datos que se almacenan en cada estructura para
  evitar repetir información innecesariamente.
  b. Un módulo recursivo que reciba la estructura generada en i) y retorne el código de
  bicicleta más grande.
  c. Un módulo recursivo que reciba la estructura generada en ii) y retorne el código de
  bicicleta más pequeño.
  d. Un módulo recursivo que reciba la estructura generada en i) y un número de cliente.
  Debe retornar la cantidad de alquileres realizados por dicho cliente.
  e. Un módulo recursivo que reciba la estructura generada en ii) y un número de cliente.
  Debe retornar la cantidad de alquileres realizados por dicho cliente.
  f. Un módulo que reciba la estructura generada en i) y genere una nueva estructura
  ordenada por código de bicicleta, donde cada código aparezca una única vez junto con
  la cantidad total de horas alquiladas.
  g. Un módulo que reciba la estructura generada en ii) y genere una nueva estructura
  ordenada por código de bicicleta, donde cada código aparezca una única vez junto con
  la cantidad total de horas alquiladas.
  h. Un módulo recursivo que reciba la estructura generada en g) y muestre su contenido.
  i. Un módulo recursivo que reciba la estructura generada en i) y dos códigos de bicicleta.
  Debe retornar el importe total recaudado por los alquileres de las bicicletas cuyos
  códigos se encuentren comprendidos entre los dos valores recibidos, inclusive.
  j. Un módulo recursivo que reciba la estructura generada en ii) y dos códigos de bicicleta.
  Debe retornar el importe total recaudado por los alquileres de las bicicletas cuyos
  códigos se encuentren comprendidos entre los dos valores recibidos, inclusive. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var).
     i.  ABB por codigo con UN alquiler por nodo; los repetidos a la DERECHA.
         Cada nodo guarda el alquiler completo (el codigo es la clave).
     ii. Arbol de listas por codigo: UN nodo por bicicleta y la lista de sus
         alquileres. "No repetir informacion" -> en la lista NO va el codigo
         (cliente, dia, horas, importe).
     El corte es codigo = 0: se lee primero.
  b) Maximo de la clave en i): el nodo de mas a la derecha (un solo camino).
  c) Minimo de la clave en ii): el nodo de mas a la izquierda (un solo camino).
  d) e) El cliente NO es la clave -> recorrido COMPLETO (en e) tambien de cada
     lista).
  f) g) Nueva estructura: lista ordenada por codigo con (codigo, horas totales).
     Se recorre el arbol al reves (HD - nodo - HI) y se agrega adelante: la
     lista queda de menor a mayor.
     En f), como los repetidos van a la derecha, en ese recorrido los codigos
     iguales aparecen SEGUIDOS: si el codigo es igual al primero de la lista
     se suman las horas; si no, se agrega un nodo nuevo.
     En g), cada nodo ya es una bicicleta: se suman las horas de su lista.
  h) Recorrido RECURSIVO de la lista de g).
  i) j) El codigo ES la clave y el rango es INCLUSIVE -> poda con < y >.
     En j) se suman los importes de toda la lista de cada bicicleta del rango. }

type
  { Lo que se lee (y lo que guarda cada nodo del arbol i) }
  alquiler = record
               codigo: integer;
               cliente: integer;
               dia: integer;
               horas: integer;
               importe: real;
             end;

  { Estructura i) }
  arbol1 = ^nodo1;
  nodo1 = record
            dato: alquiler;
            HI: arbol1;
            HD: arbol1;
          end;

  { Estructura ii): lo que va en la lista (sin el codigo) }
  alquilerSinCod = record
                     cliente: integer;
                     dia: integer;
                     horas: integer;
                     importe: real;
                   end;

  lista = ^nodoLista;
  nodoLista = record
                dato: alquilerSinCod;
                sig: lista;
              end;

  infoBici = record
               codigo: integer;
               alquileres: lista;
             end;

  arbol2 = ^nodo2;
  nodo2 = record
            dato: infoBici;
            HI: arbol2;
            HD: arbol2;
          end;

  { Estructura de f) y g) }
  codHoras = record
               codigo: integer;
               horas: integer;
             end;

  listaHoras = ^nodoHoras;
  nodoHoras = record
                dato: codHoras;
                sig: listaHoras;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un alquiler al azar. Primero el codigo, que es el corte. }
procedure leerAlquiler (var al: alquiler);
begin
  al.codigo:= random(40);                      { 0..39: puede salir el 0 }
  if (al.codigo <> 0) then
  begin
    al.cliente:= random(30) + 1;               { rango chico para que se repitan }
    al.dia:= random(31) + 1;
    al.horas:= random(8) + 1;
    al.importe:= al.horas * 1500;
  end;
end;

{ Estructura i): ABB por codigo, repetidos a la derecha }
procedure InsertarArbol1 (var a: arbol1; al: alquiler);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= al;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (al.codigo < a^.dato.codigo) then
    InsertarArbol1(a^.HI, al)
  else
    InsertarArbol1(a^.HD, al);
end;

procedure AgregarAdelante (var L: lista; d: alquilerSinCod);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= d;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Estructura ii): arbol de listas por codigo }
procedure InsertarArbol2 (var a: arbol2; cod: integer; d: alquilerSinCod);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.codigo:= cod;
    a^.dato.alquileres:= nil;
    AgregarAdelante(a^.dato.alquileres, d);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (cod = a^.dato.codigo) then
    AgregarAdelante(a^.dato.alquileres, d)
  else if (cod < a^.dato.codigo) then
    InsertarArbol2(a^.HI, cod, d)
  else
    InsertarArbol2(a^.HD, cod, d);
end;

procedure AgregarAdelanteHoras (var L: listaHoras; cod, horas: integer);
var
  nuevo: listaHoras;
begin
  new(nuevo);
  nuevo^.dato.codigo:= cod;
  nuevo^.dato.horas:= horas;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Cuenta los alquileres de un cliente en una lista (recursivo) }
function ContarClienteLista (L: lista; cli: integer): integer;
begin
  if (L = nil) then
    ContarClienteLista:= 0
  else if (L^.dato.cliente = cli) then
    ContarClienteLista:= 1 + ContarClienteLista(L^.sig, cli)
  else
    ContarClienteLista:= ContarClienteLista(L^.sig, cli);
end;

{ Suma las horas de una lista }
function SumarHorasLista (L: lista): integer;
var
  total: integer;
begin
  total:= 0;
  while (L <> nil) do
  begin
    total:= total + L^.dato.horas;
    L:= L^.sig;
  end;
  SumarHorasLista:= total;
end;

{ Suma los importes de una lista }
function SumarImportesLista (L: lista): real;
var
  total: real;
begin
  total:= 0;
  while (L <> nil) do
  begin
    total:= total + L^.dato.importe;
    L:= L^.sig;
  end;
  SumarImportesLista:= total;
end;

{ f) Recorrido HD - nodo - HI: los codigos iguales aparecen seguidos }
procedure ArmarHoras1 (a: arbol1; var L: listaHoras);
begin
  if (a <> nil) then
  begin
    ArmarHoras1(a^.HD, L);
    if (L <> nil) and (L^.dato.codigo = a^.dato.codigo) then
      L^.dato.horas:= L^.dato.horas + a^.dato.horas          { mismo codigo: sumo }
    else
      AgregarAdelanteHoras(L, a^.dato.codigo, a^.dato.horas); { codigo nuevo }
    ArmarHoras1(a^.HI, L);
  end;
end;

{ g) Recorrido HD - nodo - HI: cada nodo es una bicicleta distinta }
procedure ArmarHoras2 (a: arbol2; var L: listaHoras);
begin
  if (a <> nil) then
  begin
    ArmarHoras2(a^.HD, L);
    AgregarAdelanteHoras(L, a^.dato.codigo, SumarHorasLista(a^.dato.alquileres));
    ArmarHoras2(a^.HI, L);
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarAlquileres (var a1: arbol1; var a2: arbol2);
var
  al: alquiler;
  d: alquilerSinCod;
begin
  a1:= nil;
  a2:= nil;
  leerAlquiler(al);
  while (al.codigo <> 0) do
  begin
    InsertarArbol1(a1, al);                                  { i }
    d.cliente:= al.cliente;
    d.dia:= al.dia;
    d.horas:= al.horas;
    d.importe:= al.importe;
    InsertarArbol2(a2, al.codigo, d);                        { ii }
    leerAlquiler(al);
  end;
end;

{ Inciso b: codigo mas grande en i) (el de mas a la derecha) }
function MaxCodigo (a: arbol1): integer;
begin
  if (a = nil) then
    MaxCodigo:= -1                                           { arbol vacio }
  else if (a^.HD = nil) then
    MaxCodigo:= a^.dato.codigo
  else
    MaxCodigo:= MaxCodigo(a^.HD);
end;

{ Inciso c: codigo mas chico en ii) (el de mas a la izquierda) }
function MinCodigo (a: arbol2): integer;
begin
  if (a = nil) then
    MinCodigo:= -1                                           { arbol vacio }
  else if (a^.HI = nil) then
    MinCodigo:= a^.dato.codigo
  else
    MinCodigo:= MinCodigo(a^.HI);
end;

{ Inciso d: alquileres de un cliente en i) (recorrido completo) }
function ClienteEnArbol1 (a: arbol1; cli: integer): integer;
begin
  if (a = nil) then
    ClienteEnArbol1:= 0
  else if (a^.dato.cliente = cli) then
    ClienteEnArbol1:= 1 + ClienteEnArbol1(a^.HI, cli) + ClienteEnArbol1(a^.HD, cli)
  else
    ClienteEnArbol1:= ClienteEnArbol1(a^.HI, cli) + ClienteEnArbol1(a^.HD, cli);
end;

{ Inciso e: alquileres de un cliente en ii) (recorrido completo + listas) }
function ClienteEnArbol2 (a: arbol2; cli: integer): integer;
begin
  if (a = nil) then
    ClienteEnArbol2:= 0
  else
    ClienteEnArbol2:= ContarClienteLista(a^.dato.alquileres, cli)
                      + ClienteEnArbol2(a^.HI, cli)
                      + ClienteEnArbol2(a^.HD, cli);
end;

{ Inciso f }
procedure HorasDesdeArbol1 (a: arbol1; var L: listaHoras);
begin
  L:= nil;
  ArmarHoras1(a, L);
end;

{ Inciso g }
procedure HorasDesdeArbol2 (a: arbol2; var L: listaHoras);
begin
  L:= nil;
  ArmarHoras2(a, L);
end;

{ Inciso h: muestra la lista de g) en forma recursiva }
procedure MostrarHoras (L: listaHoras);
begin
  if (L <> nil) then
  begin
    writeln('  Bicicleta ', L^.dato.codigo, ': ', L^.dato.horas, ' horas');
    MostrarHoras(L^.sig);
  end;
end;

{ Inciso i: importe total de los codigos entre c1 y c2 (INCLUSIVE) en i) }
function ImporteRango1 (a: arbol1; c1, c2: integer): real;
begin
  if (a = nil) then
    ImporteRango1:= 0
  else if (a^.dato.codigo < c1) then
    ImporteRango1:= ImporteRango1(a^.HD, c1, c2)             { muy chico: solo derecha }
  else if (a^.dato.codigo > c2) then
    ImporteRango1:= ImporteRango1(a^.HI, c1, c2)             { muy grande: solo izquierda }
  else
    ImporteRango1:= a^.dato.importe + ImporteRango1(a^.HI, c1, c2)
                    + ImporteRango1(a^.HD, c1, c2);
end;

{ Inciso j: importe total de los codigos entre c1 y c2 (INCLUSIVE) en ii) }
function ImporteRango2 (a: arbol2; c1, c2: integer): real;
begin
  if (a = nil) then
    ImporteRango2:= 0
  else if (a^.dato.codigo < c1) then
    ImporteRango2:= ImporteRango2(a^.HD, c1, c2)
  else if (a^.dato.codigo > c2) then
    ImporteRango2:= ImporteRango2(a^.HI, c1, c2)
  else
    ImporteRango2:= SumarImportesLista(a^.dato.alquileres)
                    + ImporteRango2(a^.HI, c1, c2)
                    + ImporteRango2(a^.HD, c1, c2);
end;


{ ==================== Programa principal ==================== }
var
  a1: arbol1;
  a2: arbol2;
  Lf, Lg: listaHoras;
  cli, c1, c2, aux: integer;
begin
  randomize;

  CargarAlquileres(a1, a2);                                   { a }

  writeln('Codigo mas grande (i): ', MaxCodigo(a1));          { b }
  writeln('Codigo mas chico (ii): ', MinCodigo(a2));          { c }

  write('Ingrese un numero de cliente: ');
  readln(cli);
  writeln('Alquileres del cliente (i): ', ClienteEnArbol1(a1, cli));    { d }
  writeln('Alquileres del cliente (ii): ', ClienteEnArbol2(a2, cli));   { e }

  HorasDesdeArbol1(a1, Lf);                                   { f }
  writeln('Horas por bicicleta (desde i):');
  MostrarHoras(Lf);

  HorasDesdeArbol2(a2, Lg);                                   { g }
  writeln('Horas por bicicleta (desde ii):');
  MostrarHoras(Lg);                                           { h }

  write('Ingrese el primer codigo: ');
  readln(c1);
  write('Ingrese el segundo codigo: ');
  readln(c2);
  if (c1 > c2) then
  begin
    aux:= c1;
    c1:= c2;
    c2:= aux;
  end;
  writeln('Importe entre ', c1, ' y ', c2, ' (i): $', ImporteRango1(a1, c1, c2):0:2);    { i }
  writeln('Importe entre ', c1, ' y ', c2, ' (ii): $', ImporteRango2(a2, c1, c2):0:2);   { j }
end.