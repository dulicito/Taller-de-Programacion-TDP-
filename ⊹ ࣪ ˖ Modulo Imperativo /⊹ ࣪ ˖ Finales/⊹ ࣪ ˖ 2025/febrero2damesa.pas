program ApellidoNombre;

{ Final - Mesa febrero - 26/02/2025 - Egresados de la universidad

  Una universidad desea organizar toda la información referida a sus estudiantes egresados. Para
  cada egresado se desea registrar su nombre, legajo (un número entero único para cada
  estudiante), ID de facultad a la que asistió (1..17) y promedio académico.
  Implemente en pascal un programa que contenga e invoque a los siguientes módulos:
  a) Un módulo que almacene todos los estudiantes egresados en una estructura que permita la
  búsqueda eficiente de estudiantes por legajo. La lectura finaliza hasta leer el estudiante con
  promedio negativo.
  b) Un módulo que reciba la estructura generada en a) y devuelva para cada facultad una
  estructura eficiente para la búsqueda por promedio.
  c) Un módulo que reciba la estructura generada en b), un ID de facultad e imprima nombre y
  apellido del estudiante con mejor promedio de esa facultad }

{ DECISIONES:
  El nombre es TEXTO -> string. El promedio es real.
  El enunciado pide imprimir "nombre y apellido" pero solo registra "nombre":
  se toma el campo nombre como el nombre completo (nombre y apellido).
  a) "Busqueda eficiente por legajo" -> ABB por legajo, UN estudiante por nodo.
     El legajo es UNICO -> si se repitiera, el repetido se ignora.
     El corte es promedio NEGATIVO: se lee primero el promedio y si es < 0
     no se lee el resto.
  b) "Para cada facultad" (1..17) -> vector [1..17] de arboles, todos en nil
     antes de cargar. "Eficiente para la busqueda por promedio" -> cada
     posicion es un ABB por promedio; los promedios repetidos van a la DERECHA.
     La facultad NO es la clave del arbol de a) -> se recorre el arbol de a)
     COMPLETO y cada estudiante se inserta en el arbol de SU facultad
     (acceso directo v[facultad]). En los arboles de b) no se guarda la
     facultad: ya es el indice del vector.
  c) Recibe el vector de b) -> acceso directo a v[ID]. El mejor promedio es el
     MAXIMO de la clave = el nodo de mas a la DERECHA: se baja solo por HD.
     Si la facultad no tiene egresados (arbol vacio) se informa. }

const
  FACULTADES = 17;

type
  rangoFac = 1..FACULTADES;

  { Lo que se lee y se guarda en el arbol de a) }
  egresado = record
               nombre: string;
               legajo: integer;
               facultad: rangoFac;
               promedio: real;
             end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: egresado;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  infoEgresado = record
                   nombre: string;
                   legajo: integer;
                   promedio: real;
                 end;

  arbolProm = ^nodoProm;
  nodoProm = record
               dato: infoEgresado;
               HI: arbolProm;
               HD: arbolProm;
             end;

  vectorFac = array [rangoFac] of arbolProm;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function NombreAlAzar: string;
var
  x: integer;
begin
  x:= random(6);
  if (x = 0) then
    NombreAlAzar:= 'Ana Gomez'
  else if (x = 1) then
    NombreAlAzar:= 'Bruno Diaz'
  else if (x = 2) then
    NombreAlAzar:= 'Carla Perez'
  else if (x = 3) then
    NombreAlAzar:= 'Diego Lopez'
  else if (x = 4) then
    NombreAlAzar:= 'Elena Ruiz'
  else
    NombreAlAzar:= 'Facundo Sosa';
end;

{ Genera un egresado al azar. Primero el promedio, que es el corte:
  una vez cada 20 sale -1 (negativo). Si no, queda entre 4.00 y 10.00. }
procedure leerEgresado (var e: egresado);
begin
  if (random(20) = 0) then
    e.promedio:= -1
  else
    e.promedio:= 4 + random(601) / 100;
  if (e.promedio >= 0) then
  begin
    e.nombre:= NombreAlAzar;
    e.legajo:= random(500) + 1;
    e.facultad:= random(FACULTADES) + 1;
  end;
end;

{ ABB por legajo. El legajo es unico: si ya existe, no se inserta. }
procedure InsertarPorLegajo (var a: arbol; e: egresado);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= e;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.legajo < a^.dato.legajo) then
    InsertarPorLegajo(a^.HI, e)
  else if (e.legajo > a^.dato.legajo) then
    InsertarPorLegajo(a^.HD, e);
  { si es igual, ya estaba cargado: no se hace nada }
end;

{ ABB por promedio, repetidos a la derecha }
procedure InsertarPorPromedio (var a: arbolProm; ie: infoEgresado);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= ie;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (ie.promedio < a^.dato.promedio) then
    InsertarPorPromedio(a^.HI, ie)
  else
    InsertarPorPromedio(a^.HD, ie);
end;

procedure InicializarVector (var v: vectorFac);
var
  f: rangoFac;
begin
  for f:= 1 to FACULTADES do
    v[f]:= nil;
end;

{ Recorrido COMPLETO del arbol por legajo: cada egresado va al arbol de su facultad }
procedure Repartir (a: arbol; var v: vectorFac);
var
  ie: infoEgresado;
begin
  if (a <> nil) then
  begin
    ie.nombre:= a^.dato.nombre;
    ie.legajo:= a^.dato.legajo;
    ie.promedio:= a^.dato.promedio;
    InsertarPorPromedio(v[a^.dato.facultad], ie);
    Repartir(a^.HI, v);
    Repartir(a^.HD, v);
  end;
end;

{ Maximo de la clave: el nodo de mas a la derecha. Devuelve nil si esta vacio. }
function NodoMaximo (a: arbolProm): arbolProm;
begin
  if (a = nil) then
    NodoMaximo:= nil
  else if (a^.HD = nil) then
    NodoMaximo:= a
  else
    NodoMaximo:= NodoMaximo(a^.HD);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarEgresados (var a: arbol);
var
  e: egresado;
begin
  a:= nil;
  leerEgresado(e);
  while (e.promedio >= 0) do
  begin
    InsertarPorLegajo(a, e);
    leerEgresado(e);
  end;
end;

{ Inciso b }
procedure ArbolesPorFacultad (a: arbol; var v: vectorFac);
begin
  InicializarVector(v);
  Repartir(a, v);
end;

{ Inciso c }
procedure MejorPromedio (v: vectorFac; id: rangoFac);
var
  nodo: arbolProm;
begin
  nodo:= NodoMaximo(v[id]);
  if (nodo = nil) then
    writeln('La facultad ', id, ' no tiene egresados')
  else
    writeln('Mejor promedio de la facultad ', id, ': ', nodo^.dato.nombre,
            ' (', nodo^.dato.promedio:0:2, ')');
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorFac;
  id: integer;
begin
  randomize;

  CargarEgresados(a);                                         { a }

  ArbolesPorFacultad(a, v);                                   { b }

  write('Ingrese un ID de facultad (1..17): ');
  readln(id);
  if (id >= 1) and (id <= FACULTADES) then
    MejorPromedio(v, id)                                      { c }
  else
    writeln('ID de facultad invalido');
end.