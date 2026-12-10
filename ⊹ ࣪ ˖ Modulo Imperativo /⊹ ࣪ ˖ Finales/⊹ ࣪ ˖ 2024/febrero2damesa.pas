program ApellidoNombre;

{ Final - Mesa febrero (2da) - 20/02/2024 - Algoritmos y Programacion I (autoevaluaciones)

  La cátedra de Algoritmos y Programación I necesita un sistema para inscribir a todos los
  alumnos que vayan a cursar en el próximo semestre. De cada alumno se desea registrar su
  nombre, legajo y cantidad de autoevaluaciones aprobadas (inicialmente en cero).
  Implemente en Pascal un programa que posea los siguientes módulos:
  a) Un módulo que realice el registro de los alumnos almacenando toda la información en una
  estructura que permita la búsqueda eficiente de alumnos por legajo. La carga finaliza al
  leer el alumno con legajo igual a cero.
  b) Un módulo que reciba la estructura generada en a), un número de legajo y aumente en una
  unidad la cantidad de autoevaluaciones aprobadas para el alumno. Nota: el número de
  legajo podría no pertenecer a ningún alumno previamente almacenado.
  c) Un módulo que reciba la estructura generada en a) y devuelva una lista de alumnos
  ordenada por nombre de todos los alumnos que aprobaron al menos tres autoevaluaciones. }

{ DECISIONES:
  El nombre es TEXTO -> string.
  a) "Busqueda eficiente por legajo" -> ABB por legajo, UN alumno por nodo.
     Se leen solo nombre y legajo: la cantidad de autoevaluaciones NO se lee,
     se pone en 0 al cargar. El legajo es unico por alumno; si se repitiera,
     el repetido se ignora (no se inscribe dos veces).
     El corte es legajo = 0: se lee primero.
  b) El legajo ES la clave -> se busca por un solo camino y se suma 1 en ese
     nodo. Si el legajo no existe se llega a nil y no se modifica nada; el
     modulo informa con un boolean si lo encontro.
     El arbol no necesita var: se modifica el CONTENIDO del nodo a traves del
     puntero, no el puntero.
  c) El nombre NO es la clave -> recorrido COMPLETO; los alumnos con 3 o mas
     autoevaluaciones se insertan ORDENADOS por nombre (insertar ordenado). }

type
  alumno = record
             nombre: string;
             legajo: integer;
             autoevaluaciones: integer;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: alumno;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso c) }
  lista = ^nodoLista;
  nodoLista = record
                dato: alumno;
                sig: lista;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function NombreAlAzar: string;
begin
  case random(8) of
    0: NombreAlAzar:= 'Ana';
    1: NombreAlAzar:= 'Bruno';
    2: NombreAlAzar:= 'Carla';
    3: NombreAlAzar:= 'Diego';
    4: NombreAlAzar:= 'Eva';
    5: NombreAlAzar:= 'Facundo';
    6: NombreAlAzar:= 'Gina';
    7: NombreAlAzar:= 'Hernan';
  end;
end;

{ Genera un alumno al azar. Primero el legajo, que es el corte. }
procedure leerAlumno (var al: alumno);
begin
  al.legajo:= random(100);                     { 0..99: puede salir el 0 }
  if (al.legajo <> 0) then
  begin
    al.nombre:= NombreAlAzar;
    al.autoevaluaciones:= 0;                   { inicialmente en cero }
  end;
end;

{ ABB por legajo. Si el legajo ya existe, no se inserta de nuevo. }
procedure InsertarArbol (var a: arbol; al: alumno);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= al;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (al.legajo < a^.dato.legajo) then
    InsertarArbol(a^.HI, al)
  else if (al.legajo > a^.dato.legajo) then
    InsertarArbol(a^.HD, al);
  { si es igual, el alumno ya esta inscripto: no se hace nada }
end;

{ Busca un legajo bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; leg: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (leg = a^.dato.legajo) then
    Buscar:= a
  else if (leg < a^.dato.legajo) then
    Buscar:= Buscar(a^.HI, leg)
  else
    Buscar:= Buscar(a^.HD, leg);
end;

{ Inserta en la lista manteniendo el orden alfabetico por nombre }
procedure InsertarOrdenado (var L: lista; al: alumno);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= al;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.nombre < al.nombre) do
  begin
    ant:= act;
    act:= act^.sig;
  end;
  if (ant = nil) then
    L:= nuevo
  else
    ant^.sig:= nuevo;
  nuevo^.sig:= act;
end;

{ Recorrido COMPLETO: alumnos con 3 o mas autoevaluaciones, ordenados por nombre }
procedure RecorrerAprobados (a: arbol; var L: lista);
begin
  if (a <> nil) then
  begin
    if (a^.dato.autoevaluaciones >= 3) then
      InsertarOrdenado(L, a^.dato);
    RecorrerAprobados(a^.HI, L);
    RecorrerAprobados(a^.HD, L);
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  ', L^.dato.nombre, ' (legajo ', L^.dato.legajo, '): ',
            L^.dato.autoevaluaciones, ' autoevaluaciones');
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarAlumnos (var a: arbol);
var
  al: alumno;
begin
  a:= nil;
  leerAlumno(al);
  while (al.legajo <> 0) do
  begin
    InsertarArbol(a, al);
    leerAlumno(al);
  end;
end;

{ Inciso b: suma 1 si el legajo existe. encontre informa si existia. }
procedure AumentarAutoevaluacion (a: arbol; leg: integer; var encontre: boolean);
var
  nodo: arbol;
begin
  nodo:= Buscar(a, leg);
  if (nodo = nil) then
    encontre:= false
  else
  begin
    nodo^.dato.autoevaluaciones:= nodo^.dato.autoevaluaciones + 1;
    encontre:= true;
  end;
end;

{ Inciso c }
procedure AlumnosConTres (a: arbol; var L: lista);
begin
  L:= nil;
  RecorrerAprobados(a, L);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  i, leg, noExisten: integer;
  encontre: boolean;
begin
  randomize;

  CargarAlumnos(a);                                           { a }

  { Para probar b): se aprueban 300 autoevaluaciones de legajos al azar }
  noExisten:= 0;
  for i:= 1 to 300 do
  begin
    leg:= random(100) + 1;
    AumentarAutoevaluacion(a, leg, encontre);                 { b }
    if not encontre then
      noExisten:= noExisten + 1;
  end;
  writeln('Legajos que no existian: ', noExisten);

  write('Ingrese un legajo para sumarle una autoevaluacion: ');
  readln(leg);
  AumentarAutoevaluacion(a, leg, encontre);                   { b }
  if encontre then
    writeln('Se sumo una autoevaluacion al legajo ', leg)
  else
    writeln('El legajo ', leg, ' no pertenece a ningun alumno');

  AlumnosConTres(a, L);                                       { c }
  writeln('Alumnos con al menos 3 autoevaluaciones (por nombre):');
  InformarLista(L);
end.