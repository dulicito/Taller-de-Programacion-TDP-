program ApellidoNombre;

{ Final - Mesa febrero (1ra) - 06/02/2024 - Atletismo (400 metros)

  Una escuela secundaria organiza un concurso de atletismo entre todos sus alumnos. Cada alumno
  debe correr 400 metros y se le toma el tiempo en minutos (un número real) que llevó realizar el
  recorrido. De los alumnos se desea registrar su nombre, DNI y el tiempo registrado.
  Implemente en Pascal un programa que invoque a:
  a) Un módulo que realice la registración de los alumnos almacenando toda la información en
  una estructura que permita la búsqueda eficiente de alumnos por tiempo registrado. La carga
  finaliza al leer el alumno con DNI igual a cero.
  b) Un módulo que reciba la estructura generada en a), un rango de tiempo en minutos (dos
  números reales, por ejemplo: 2,5 y 3,2) y devuelva una lista ordenada por tiempo registrado;
  donde en esta lista se encuentren todos los alumnos cuyo tiempo registrado esté incluido en el
  rango recibido. Nota: este módulo debe ser lo más eficiente posible en cuánto a
  tiempo de ejecución.
  c) Un módulo que reciba la estructura generada en a) y devuelva el nombre y DNI del alumno
  más rápido (el que menos tiempo tardó). }

{ DECISIONES:
  El nombre es TEXTO -> string (el resto: integer y real).
  a) "Busqueda eficiente por tiempo" -> ABB ordenado por TIEMPO, un alumno por
     nodo. Dos alumnos pueden tardar lo mismo -> los tiempos repetidos van a la
     DERECHA. El corte es DNI = 0: se lee primero y si es 0 no se lee el resto.
  b) El tiempo ES la clave y el rango esta "incluido" -> poda de los dos lados:
       tiempo < t1  -> solo HD
       tiempo > t2  -> solo HI
       si esta en el rango -> HD - nodo - HI con agregar adelante:
       la lista queda ordenada por tiempo de MENOR a MAYOR.
     Si el usuario ingresa t1 > t2, se intercambian en el programa principal.
  c) El mas rapido es el de MENOR tiempo = el nodo de mas a la IZQUIERDA.
     No hace falta recorrer todo el arbol: se baja solo por HI.
     Devuelve DOS valores (nombre y DNI) -> procedimiento con dos parametros var.
     Si el arbol esta vacio se devuelve DNI = -1 para avisar. }

type
  alumno = record
             nombre: string;
             dni: integer;
             tiempo: real;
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
var
  x: integer;
begin
  x:= random(5);
  if (x = 0) then
    NombreAlAzar:= 'Ana'
  else if (x = 1) then
    NombreAlAzar:= 'Bruno'
  else if (x = 2) then
    NombreAlAzar:= 'Carla'
  else if (x = 3) then
    NombreAlAzar:= 'Diego'
  else
    NombreAlAzar:= 'Elena';
end;

{ Genera un alumno al azar. Primero el DNI, que es el corte (random(40)
  puede dar 0). El tiempo queda entre 1.50 y 4.49 minutos. }
procedure leerAlumno (var al: alumno);
begin
  al.dni:= random(40);
  if (al.dni <> 0) then
  begin
    al.nombre:= NombreAlAzar;
    al.tiempo:= 1.5 + random(300) / 100;
  end;
end;

{ ABB por tiempo, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; al: alumno);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= al;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (al.tiempo < a^.dato.tiempo) then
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

{ Tiempo en [t1, t2] con poda de los dos lados.
  HD - nodo - HI con agregar adelante: lista de menor a mayor tiempo. }
procedure RecorrerRango (a: arbol; t1, t2: real; var L: lista);
begin
  if (a <> nil) then
  begin
    if (a^.dato.tiempo < t1) then
      RecorrerRango(a^.HD, t1, t2, L)                  { muy rapido: solo derecha }
    else if (a^.dato.tiempo > t2) then
      RecorrerRango(a^.HI, t1, t2, L)                  { muy lento: solo izquierda }
    else
    begin
      RecorrerRango(a^.HD, t1, t2, L);
      AgregarAdelante(L, a^.dato);
      RecorrerRango(a^.HI, t1, t2, L);
    end;
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  ', L^.dato.tiempo:0:2, ' min - ', L^.dato.nombre, ' - DNI ', L^.dato.dni);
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
procedure AlumnosEnRango (a: arbol; t1, t2: real; var L: lista);
begin
  L:= nil;
  RecorrerRango(a, t1, t2, L);
end;

{ Inciso c: el minimo esta en el nodo de mas a la izquierda }
procedure MasRapido (a: arbol; var nombre: string; var dni: integer);
begin
  if (a = nil) then
    dni:= -1                                           { arbol vacio }
  else if (a^.HI = nil) then
  begin
    nombre:= a^.dato.nombre;
    dni:= a^.dato.dni;
  end
  else
    MasRapido(a^.HI, nombre, dni);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  t1, t2, aux: real;
  nombre: string;
  dni: integer;
begin
  randomize;

  CargarAlumnos(a);                                           { a }

  write('Ingrese el tiempo minimo del rango: ');
  readln(t1);
  write('Ingrese el tiempo maximo del rango: ');
  readln(t2);
  if (t1 > t2) then
  begin
    aux:= t1;
    t1:= t2;
    t2:= aux;
  end;
  AlumnosEnRango(a, t1, t2, L);                               { b }
  writeln('Alumnos con tiempo entre ', t1:0:2, ' y ', t2:0:2, ':');
  InformarLista(L);

  MasRapido(a, nombre, dni);                                  { c }
  if (dni = -1) then
    writeln('No se registraron alumnos')
  else
    writeln('Alumno mas rapido: ', nombre, ' - DNI ', dni);
end.