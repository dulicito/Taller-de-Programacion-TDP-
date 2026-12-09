program ApellidoNombre;  

{ P34 - Examenes finales de una catedra
  Redictado - Tema 1 - 07/04/2025

  Se desea analizar los exámenes finales de una cátedra. De cada final se conoce: legajo
  del alumno, nota y fecha del examen. Un mismo alumno pudo haber rendido más de un
  final. Los exámenes a analizar son todos los que se tomaron entre 2011 y 2024, ambos
  inclusive. Realice un programa que contenga:
  a)  Un módulo que lea finales (sin ningún orden preestablecido), hasta leer un examen
  con legajo -1, y los almacene en una estructura agrupada por año. En cada año los
  exámenes deben quedar ordenados por nota de manera descendente.
  b)  Un módulo que reciba la estructura generada en a) y devuelva otra estructura con
  los exámenes cuya nota sea mayor a un valor recibido por parámetro. Esta
  estructura debe ser eficiente para la búsqueda por legajo.
  c)  Un módulo que reciba la estructura generada en b) y devuelva la cantidad de
  exámenes que rindió un alumno cuyo legajo se recibe por parámetro. }

{ DECISIONES:
  a) "Agrupada por anio" y los anios son conocidos (2011..2024) -> vector
     [2011..2024] de listas. Cada lista se arma con InsertarOrdenado por nota
     de mayor a menor (descendente).
  b) Como cada lista esta ordenada de mayor a menor nota, se recorre solo
     mientras la nota sea mayor al valor: apenas aparece una nota menor o igual,
     se corta (las que siguen son todavia mas chicas).
     "Eficiente para la busqueda por legajo" -> ABB por legajo. Como un alumno
     puede tener varios examenes, es un arbol de listas: un nodo por legajo y la
     lista de sus examenes.
  c) El legajo ES la clave del arbol de b): se busca por un solo camino y se
     cuenta la lista de ese nodo. Si el legajo no esta, la cantidad es 0. }

type
  rango_anios = 2011..2024;

  Fecha = record
            dia: integer;
            mes: integer;
            anio: rango_anios;
          end;

  Examen = record
             legajo: integer;
             nota: integer;
             fecha: Fecha;
           end;

  lista = ^nodoLista;
  nodoLista = record
                dato: Examen;
                sig: lista;
              end;

  { Estructura del inciso a) }
  vectorAnios = array [rango_anios] of lista;

  { Estructura del inciso b) }
  alumno = record
             legajo: integer;
             examenes: lista;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: alumno;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Modulo de la catedra, corregido: el original preguntaba por la nota antes de
  asignarla. El corte es por legajo, asi que se genera primero el legajo. }
procedure LeerExamen (var e: Examen);
begin
  e.legajo:= random(300) - 1;                  { -1..298: puede salir el -1 }
  if (e.legajo <> -1) then
  begin
    e.nota:= random(10) + 1;                   { 1..10 }
    e.fecha.dia:= random(28) + 1;
    e.fecha.mes:= random(12) + 1;
    e.fecha.anio:= random(14) + 2011;          { 2011..2024 }
  end;
end;

procedure InicializarVector (var v: vectorAnios);
var
  i: rango_anios;
begin
  for i:= 2011 to 2024 do
    v[i]:= nil;
end;

{ Inserta en la lista manteniendo el orden por nota de MAYOR a MENOR }
procedure InsertarOrdenadoDesc (var L: lista; e: Examen);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= e;
  ant:= L;
  act:= L;
  while (act <> nil) and (act^.dato.nota > e.nota) do    { > porque es descendente }
  begin
    ant:= act;
    act:= act^.sig;
  end;
  if (act = L) then
    L:= nuevo
  else
    ant^.sig:= nuevo;
  nuevo^.sig:= act;
end;

procedure AgregarAdelante (var L: lista; e: Examen);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= e;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por legajo: si el legajo existe, agrega el examen a su lista;
  si no existe, crea el nodo }
procedure InsertarArbol (var a: arbol; e: Examen);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.legajo:= e.legajo;
    a^.dato.examenes:= nil;
    AgregarAdelante(a^.dato.examenes, e);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.legajo = a^.dato.legajo) then
    AgregarAdelante(a^.dato.examenes, e)
  else if (e.legajo < a^.dato.legajo) then
    InsertarArbol(a^.HI, e)
  else
    InsertarArbol(a^.HD, e);
end;

{ Busca un legajo bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; legajo: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (legajo = a^.dato.legajo) then
    Buscar:= a
  else if (legajo < a^.dato.legajo) then
    Buscar:= Buscar(a^.HI, legajo)
  else
    Buscar:= Buscar(a^.HD, legajo);
end;

{ Devuelve la cantidad de elementos de una lista }
function ContarLista (L: lista): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarLista:= cant;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarFinales (var v: vectorAnios);
var
  e: Examen;
begin
  InicializarVector(v);
  LeerExamen(e);
  while (e.legajo <> -1) do
  begin
    InsertarOrdenadoDesc(v[e.fecha.anio], e);   { va a la lista de su anio }
    LeerExamen(e);
  end;
end;

{ Inciso b }
procedure GenerarArbol (v: vectorAnios; valor: integer; var a: arbol);
var
  i: rango_anios;
  L: lista;
begin
  a:= nil;
  for i:= 2011 to 2024 do
  begin
    L:= v[i];
    while (L <> nil) and (L^.dato.nota > valor) do   { corta en la primera nota <= valor }
    begin
      InsertarArbol(a, L^.dato);
      L:= L^.sig;
    end;
  end;
end;

{ Inciso c }
function CantidadExamenes (a: arbol; legajo: integer): integer;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, legajo);
  if (nodo <> nil) then
    CantidadExamenes:= ContarLista(nodo^.dato.examenes)
  else
    CantidadExamenes:= 0;                        { el legajo no esta }
end;


{ ==================== Programa principal ==================== }
var
  v: vectorAnios;
  a: arbol;
  valor, legajo: integer;
begin
  randomize;

  CargarFinales(v);                                          { a }

  write('Ingrese la nota minima (se toman las mayores): ');
  readln(valor);
  GenerarArbol(v, valor, a);                                 { b }

  write('Ingrese un legajo: ');
  readln(legajo);
  writeln('Examenes del legajo ', legajo, ' con nota mayor a ', valor, ': ',
          CantidadExamenes(a, legajo));                      { c }
end.