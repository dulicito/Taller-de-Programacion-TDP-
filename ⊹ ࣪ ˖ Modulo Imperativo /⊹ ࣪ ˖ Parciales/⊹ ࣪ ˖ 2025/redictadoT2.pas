program ApellidoNombre;   

{ P35 - Examenes finales de una catedra (variante)
  Redictado - Tema 2 - 07/04/2025

  Se desea analizar los exámenes finales de una cátedra. De cada final se conoce: legajo
  del alumno, nota (un real entre 0 y 100) y fecha del examen. Un mismo alumno pudo
  haber rendido más de un final. Los exámenes a analizar son todos los que se tomaron
  entre 2011 y 2024, ambos inclusive. Realice un programa que contenga:
  a)  Un módulo que lea exámenes, hasta leer un examen con legajo -1, y los almacene
  en una estructura eficiente para la búsqueda por nota.
  b)  Un módulo que reciba la estructura generada en a) y devuelva otra estructura con
  los exámenes cuya nota sea menor a un valor recibido por parámetro. Esta
  estructura debe estar agrupada por año y ordenada por legajo.
  c)  Un módulo que reciba la estructura generada en b) y devuelva la cantidad de
  exámenes que rindió un alumno cuyo legajo se recibe por parámetro. }

{ DECISIONES:
  a) "Eficiente para la busqueda por nota" -> ABB ordenado por nota (real).
     Un nodo por examen; las notas repetidas van a la derecha.
  b) La nota ES la clave del arbol -> poda para "menores a un valor":
     si la nota del nodo es >= valor, ese nodo y todo su lado derecho quedan
     afuera, y se sigue solo por la izquierda.
     "Agrupada por anio" (2011..2024, conocidos) -> vector [2011..2024] de listas.
     "Ordenada por legajo" -> cada lista con InsertarOrdenado por legajo (ascendente).
  c) El alumno puede tener examenes en varios anios: se miran las 14 listas.
     Como cada lista esta ordenada por legajo, en cada una se saltean los
     legajos menores, se cuentan los iguales y se corta. }

type
  rango_anios = 2011..2024;

  Fecha = record
            dia: integer;
            mes: integer;
            anio: rango_anios;
          end;

  Examen = record
             legajo: integer;
             nota: real;
             fecha: Fecha;
           end;

  { Estructura del inciso a) }
  arbol = ^nodoArbol;
  nodoArbol = record
                dato: Examen;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: Examen;
                sig: lista;
              end;
  vectorAnios = array [rango_anios] of lista;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un examen al azar. Primero el legajo, que es el corte. }
procedure LeerExamen (var e: Examen);
begin
  e.legajo:= random(300) - 1;                  { -1..298: puede salir el -1 }
  if (e.legajo <> -1) then
  begin
    e.nota:= random(10001) / 100;              { 0.00..100.00 }
    e.fecha.dia:= random(28) + 1;
    e.fecha.mes:= random(12) + 1;
    e.fecha.anio:= random(14) + 2011;          { 2011..2024 }
  end;
end;

{ Inserta un examen en un ABB ordenado por nota (repetidos a la derecha) }
procedure InsertarPorNota (var a: arbol; e: Examen);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= e;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.nota < a^.dato.nota) then
    InsertarPorNota(a^.HI, e)
  else
    InsertarPorNota(a^.HD, e);
end;

procedure InicializarVector (var v: vectorAnios);
var
  i: rango_anios;
begin
  for i:= 2011 to 2024 do
    v[i]:= nil;
end;

{ Inserta en la lista manteniendo el orden por legajo (ascendente) }
procedure InsertarOrdenadoLegajo (var L: lista; e: Examen);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= e;
  ant:= L;
  act:= L;
  while (act <> nil) and (act^.dato.legajo < e.legajo) do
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

{ Recorre el arbol por nota CON PODA y pasa al vector los examenes con nota < valor }
procedure FiltrarMenores (a: arbol; valor: real; var v: vectorAnios);
begin
  if (a <> nil) then
  begin
    if (a^.dato.nota >= valor) then
      FiltrarMenores(a^.HI, valor, v)                  { este y su derecha no sirven }
    else
    begin
      InsertarOrdenadoLegajo(v[a^.dato.fecha.anio], a^.dato);
      FiltrarMenores(a^.HI, valor, v);
      FiltrarMenores(a^.HD, valor, v);
    end;
  end;
end;

{ Lista ordenada por legajo: saltea los menores, cuenta los iguales y corta }
function ContarLegajoEnLista (L: lista; legajo: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) and (L^.dato.legajo < legajo) do
    L:= L^.sig;
  while (L <> nil) and (L^.dato.legajo = legajo) do
  begin
    cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarLegajoEnLista:= cant;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarExamenes (var a: arbol);
var
  e: Examen;
begin
  a:= nil;
  LeerExamen(e);
  while (e.legajo <> -1) do
  begin
    InsertarPorNota(a, e);
    LeerExamen(e);
  end;
end;

{ Inciso b }
procedure GenerarVector (a: arbol; valor: real; var v: vectorAnios);
begin
  InicializarVector(v);
  FiltrarMenores(a, valor, v);
end;

{ Inciso c }
function CantidadExamenes (v: vectorAnios; legajo: integer): integer;
var
  i: rango_anios;
  total: integer;
begin
  total:= 0;
  for i:= 2011 to 2024 do
    total:= total + ContarLegajoEnLista(v[i], legajo);
  CantidadExamenes:= total;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorAnios;
  valor: real;
  legajo: integer;
begin
  randomize;

  CargarExamenes(a);                                          { a }

  write('Ingrese la nota (se toman las menores): ');
  readln(valor);
  GenerarVector(a, valor, v);                                 { b }

  write('Ingrese un legajo: ');
  readln(legajo);
  writeln('Examenes del legajo ', legajo, ' con nota menor a ', valor:2:2, ': ',
          CantidadExamenes(v, legajo));                       { c }
end.