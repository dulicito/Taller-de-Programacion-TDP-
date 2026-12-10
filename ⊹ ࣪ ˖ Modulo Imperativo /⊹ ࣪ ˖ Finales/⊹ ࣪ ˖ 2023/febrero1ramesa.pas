program ApellidoNombre;

{ Final - Mesa febrero - 09/02/2023 - Concurso de fotografia

  Una escuela secundaria organiza un concurso de fotografía entre todos sus alumnos. Cada
  alumno presenta una fotografía, la cual es valorada por un jurado experto el cuál le asigna
  un puntaje (número real) entre 0 y 100. De los alumnos se desea registrar su nombre, DNI y
  puntaje otorgado a su fotografía.
  Implemente en pascal:
  a) Un módulo que realice la inscripción de los alumnos almacenando toda la información en
  una estructura que permita la búsqueda eficiente de alumnos por puntaje otorgado. La
  carga finaliza hasta leer el alumno con DNI igual a cero.
  b) Un módulo que reciba la estructura generada en a), un rango de puntajes (dos números
  reales, por ejemplo, 60,5 y 80,2) y devuelva una lista ordenada por puntaje; donde en esta
  lista se encuentren todos los alumnos cuyo puntaje esté incluido en el rango recibido.
  Nota: este módulo debe ser lo más eficiente posible en cuánto a tiempo de ejecución.
  c) Un módulo que reciba la estructura generada en a) y devuelva el puntaje del alumno con
  DNI más chico. }

{ DECISIONES:
  El nombre es TEXTO -> string.
  a) "Busqueda eficiente por puntaje" -> ABB por puntaje (real), con UN alumno
     por nodo; los puntajes repetidos van a la derecha.
     El corte es DNI = 0: se lee primero.
  b) El puntaje ES la clave y el rango esta "incluido" -> poda con < y >
     ("lo mas eficiente posible" pide justamente la poda).
     "Ordenada por puntaje" (ascendente) -> recorrido HD - nodo - HI con
     agregar adelante: la lista queda de menor a mayor.
  c) El DNI NO es la clave -> recorrido COMPLETO buscando el DNI minimo y
     guardando su puntaje (dos parametros var). Si el arbol esta vacio se
     devuelve -1. }

type
  alumno = record
             nombre: string;
             dni: integer;
             puntaje: real;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: alumno;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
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
  case random(5) of
    0: NombreAlAzar:= 'Ana';
    1: NombreAlAzar:= 'Bruno';
    2: NombreAlAzar:= 'Carla';
    3: NombreAlAzar:= 'Diego';
    4: NombreAlAzar:= 'Eva';
  end;
end;

{ Genera un alumno al azar. Primero el DNI, que es el corte. }
procedure leerAlumno (var al: alumno);
begin
  al.dni:= random(300);                        { 0..299: puede salir el 0 }
  if (al.dni <> 0) then
  begin
    al.nombre:= NombreAlAzar;
    al.puntaje:= random(1001) / 10;            { 0.0 .. 100.0 }
  end;
end;

{ ABB por puntaje, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; al: alumno);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= al;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (al.puntaje < a^.dato.puntaje) then
    InsertarArbol(a^.HI, al)
  else
    InsertarArbol(a^.HD, al);
end;

procedure AgregarAdelante (var L: lista; al: alumno);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= al;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Puntajes entre p1 y p2 (INCLUIDOS), con poda.
  HD - nodo - HI con agregar adelante: lista de menor a mayor. }
procedure RecorrerRango (a: arbol; p1, p2: real; var L: lista);
begin
  if (a <> nil) then
  begin
    if (a^.dato.puntaje < p1) then
      RecorrerRango(a^.HD, p1, p2, L)                  { muy chico: solo derecha }
    else if (a^.dato.puntaje > p2) then
      RecorrerRango(a^.HI, p1, p2, L)                  { muy grande: solo izquierda }
    else
    begin
      RecorrerRango(a^.HD, p1, p2, L);
      AgregarAdelante(L, a^.dato);
      RecorrerRango(a^.HI, p1, p2, L);
    end;
  end;
end;

{ Recorrido COMPLETO: actualiza el DNI minimo y el puntaje de ese alumno }
procedure MinimoDni (a: arbol; var minDni: integer; var puntaje: real);
begin
  if (a <> nil) then
  begin
    if (a^.dato.dni < minDni) then
    begin
      minDni:= a^.dato.dni;
      puntaje:= a^.dato.puntaje;
    end;
    MinimoDni(a^.HI, minDni, puntaje);
    MinimoDni(a^.HD, minDni, puntaje);
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  ', L^.dato.nombre, ' (DNI ', L^.dato.dni, '): ', L^.dato.puntaje:0:1);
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
  while (al.dni <> 0) do
  begin
    InsertarArbol(a, al);
    leerAlumno(al);
  end;
end;

{ Inciso b }
procedure AlumnosEnRango (a: arbol; p1, p2: real; var L: lista);
begin
  L:= nil;
  RecorrerRango(a, p1, p2, L);
end;

{ Inciso c }
function PuntajeDniMinimo (a: arbol): real;
var
  minDni: integer;
  puntaje: real;
begin
  minDni:= 32767;                              { mayor que cualquier DNI }
  puntaje:= -1;                                { si el arbol esta vacio }
  MinimoDni(a, minDni, puntaje);
  PuntajeDniMinimo:= puntaje;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  p1, p2, aux: real;
begin
  randomize;

  CargarAlumnos(a);                                           { a }

  write('Ingrese el puntaje minimo: ');
  readln(p1);
  write('Ingrese el puntaje maximo: ');
  readln(p2);
  if (p1 > p2) then
  begin
    aux:= p1;
    p1:= p2;
    p2:= aux;
  end;
  AlumnosEnRango(a, p1, p2, L);                               { b }
  writeln('Alumnos con puntaje entre ', p1:0:1, ' y ', p2:0:1, ':');
  InformarLista(L);

  writeln('Puntaje del alumno con DNI mas chico: ',
          PuntajeDniMinimo(a):0:1);                           { c }
end.