program ApellidoNombre;

{ P08 - Alquiler de autos por patente
  Turno H - Tema 2 - 18/09/2023

  Una empresa de alquiler de autos desea procesar la información de sus alquileres.
  Implementar un programa que:
  a)  Implementar un módulo que lea información de los alquileres y retorne una
  estructura de datos eficiente para la búsqueda por patente. Para cada patente
  deben quedar almacenados juntos todos sus alquileres. De cada alquiler se lee:
  dni del cliente, patente, mes y año. La lectura finaliza con la patente 0.
  b)  Implementar un módulo que reciba la estructura generada en a) y un dni D. Este
  módulo debe retornar la cantidad de alquileres realizados por el dni D.
  c)  Implementar un módulo que reciba la estructura generada en a), un año X y dos
  patentes A y B. Este módulo debe retornar la cantidad de alquileres realizados
  para las patentes entre A y B (incluidas) durante el año X. }

{ DECISIONES:
  La patente se toma como un numero entero (la lectura finaliza con patente 0
  y solo se usan integer, real, char y boolean).
  a) "Eficiente para la busqueda por patente" -> ABB por patente.
     "Para cada patente, juntos todos sus alquileres" -> arbol de listas:
     UN nodo por patente con la lista de sus alquileres (dni, mes, anio; sin
     la patente, que ya esta en el nodo). El corte es patente = 0.
  b) El dni NO es la clave -> recorrido COMPLETO del arbol y, en cada nodo,
     de su lista entera contando los alquileres de ese dni.
  c) La patente ES la clave y el rango INCLUYE los extremos -> poda con < y >.
     El anio NO es la clave: en cada patente del rango se recorre su lista
     entera contando los alquileres de ese anio. }

type
  { Lo que se lee }
  alquilerLeido = record
                    dni: integer;
                    patente: integer;
                    mes: integer;
                    anio: integer;
                  end;

  { Lo que se guarda en la lista (sin la patente) }
  alquiler = record
               dni: integer;
               mes: integer;
               anio: integer;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: alquiler;
                sig: lista;
              end;

  infoPatente = record
                  patente: integer;
                  alquileres: lista;
                end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoPatente;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un alquiler al azar. Primero la patente, que es el corte. }
procedure leerAlquiler (var al: alquilerLeido);
begin
  al.patente:= random(300);                    { 0..299: puede salir el 0 }
  if (al.patente <> 0) then
  begin
    al.dni:= random(100) + 1;                  { rango chico para que se repitan }
    al.mes:= random(12) + 1;
    al.anio:= random(5) + 2019;                { 2019..2023 }
  end;
end;

procedure AgregarAdelante (var L: lista; al: alquiler);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= al;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por patente: si existe, agrega el alquiler a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega el alquiler }
procedure InsertarArbol (var a: arbol; pat: integer; al: alquiler);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.patente:= pat;
    a^.dato.alquileres:= nil;
    AgregarAdelante(a^.dato.alquileres, al);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (pat = a^.dato.patente) then
    AgregarAdelante(a^.dato.alquileres, al)
  else if (pat < a^.dato.patente) then
    InsertarArbol(a^.HI, pat, al)
  else
    InsertarArbol(a^.HD, pat, al);
end;

{ Cuenta los alquileres de un dni recorriendo TODA la lista }
function ContarDniLista (L: lista; dni: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.dni = dni) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarDniLista:= cant;
end;

{ Recorrido COMPLETO del arbol sumando los alquileres del dni }
function ContarDniArbol (a: arbol; dni: integer): integer;
begin
  if (a = nil) then
    ContarDniArbol:= 0
  else
    ContarDniArbol:= ContarDniLista(a^.dato.alquileres, dni)
                     + ContarDniArbol(a^.HI, dni)
                     + ContarDniArbol(a^.HD, dni);
end;

{ Cuenta los alquileres de un anio recorriendo TODA la lista }
function ContarAnioLista (L: lista; anio: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.anio = anio) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarAnioLista:= cant;
end;

{ Patentes entre pa y pb (INCLUIDAS), con poda; en cada una cuenta el anio }
function ContarEnRango (a: arbol; pa, pb, anio: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.patente < pa) then
    ContarEnRango:= ContarEnRango(a^.HD, pa, pb, anio)         { muy chica: solo derecha }
  else if (a^.dato.patente > pb) then
    ContarEnRango:= ContarEnRango(a^.HI, pa, pb, anio)         { muy grande: solo izquierda }
  else
    ContarEnRango:= ContarAnioLista(a^.dato.alquileres, anio)
                    + ContarEnRango(a^.HI, pa, pb, anio)
                    + ContarEnRango(a^.HD, pa, pb, anio);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarAlquileres (var a: arbol);
var
  al: alquilerLeido;
  g: alquiler;
begin
  a:= nil;
  leerAlquiler(al);
  while (al.patente <> 0) do
  begin
    g.dni:= al.dni;
    g.mes:= al.mes;
    g.anio:= al.anio;
    InsertarArbol(a, al.patente, g);
    leerAlquiler(al);
  end;
end;

{ Inciso b }
function AlquileresDni (a: arbol; dni: integer): integer;
begin
  AlquileresDni:= ContarDniArbol(a, dni);
end;

{ Inciso c }
function AlquileresAnioRango (a: arbol; anio, pa, pb: integer): integer;
begin
  AlquileresAnioRango:= ContarEnRango(a, pa, pb, anio);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  dni, anio, pa, pb, aux: integer;
begin
  randomize;

  CargarAlquileres(a);                                        { a }

  write('Ingrese un dni: ');
  readln(dni);
  writeln('Alquileres del dni ', dni, ': ', AlquileresDni(a, dni));      { b }

  write('Ingrese un anio: ');
  readln(anio);
  write('Ingrese la patente A: ');
  readln(pa);
  write('Ingrese la patente B: ');
  readln(pb);
  if (pa > pb) then
  begin
    aux:= pa;
    pa:= pb;
    pb:= aux;
  end;
  writeln('Alquileres del anio ', anio, ' para patentes entre ', pa, ' y ', pb,
          ' (incluidas): ', AlquileresAnioRango(a, anio, pa, pb));       { c }
end.