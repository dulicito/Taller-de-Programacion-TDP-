program ApellidoNombre;

{ Final - Mesa julio - 02/07/2024 - Mantenimiento (llamadas)

  La oficina de mantenimiento de una empresa recibe llamadas telefónicas con problemas
  reportados por distintos empleados de la empresa. En cada llamada recibe: nivel de la
  importancia del problema (un número entre 1..5), sector de la empresa donde se detectó el
  problema (un número entre 1..50), número de empleados afectados por el problema.
  Implemente en Pascal un programa que invoque a:
  a) Un módulo que simule la recepción de 100 llamadas en total con problemas reportados
  (puede generar números random) y almacene toda la información generada en una estructura
  agrupada por nivel de importancia y ordenada por sector de la empresa donde se detectó el
  problema.
  b) Un módulo que reciba la estructura generada en a) y un nivel de importancia N y
  devuelva una estructura eficiente para la búsqueda, ordenada por número de empleados
  afectados, con todos los problemas del nivel N.
  c) Un módulo que reciba la estructura generada en b) y devuelva el número de sector del
  problema con mayor cantidad de empleados afectados. }

{ DECISIONES:
  a) Son EXACTAMENTE 100 llamadas -> for de 1 a 100 (no hay corte).
     "Agrupada por nivel" (1..5) -> vector [1..5] de listas, en nil antes de
     cargar. "Ordenada por sector" -> cada lista con insertar ordenado por
     sector. En la lista no va el nivel (ya es el indice del vector).
  b) Se recorre SOLO la lista v[N] (acceso directo, no las 5) y cada problema
     se inserta en un ABB por cantidad de empleados afectados ("eficiente para
     la busqueda, ordenada por empleados"). Los repetidos van a la derecha.
  c) Recibe el ABB de b). El maximo de la clave es el nodo de MAS A LA DERECHA:
     se baja por un solo camino. Si el arbol esta vacio (nivel sin llamadas)
     se devuelve 0. }

const
  NIVELES = 5;
  LLAMADAS = 100;

type
  rangoNivel = 1..NIVELES;
  rangoSector = 1..50;

  { Lo que se genera }
  llamada = record
              nivel: rangoNivel;
              sector: rangoSector;
              empleados: integer;
            end;

  { Lo que se guarda (sin el nivel) }
  problema = record
               sector: rangoSector;
               empleados: integer;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: problema;
                sig: lista;
              end;

  vectorNiveles = array [rangoNivel] of lista;

  { Estructura del inciso b) }
  arbol = ^nodoArbol;
  nodoArbol = record
                dato: problema;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una llamada al azar }
procedure generarLlamada (var l: llamada);
begin
  l.nivel:= random(NIVELES) + 1;
  l.sector:= random(50) + 1;
  l.empleados:= random(100) + 1;
end;

procedure InicializarVector (var v: vectorNiveles);
var
  n: rangoNivel;
begin
  for n:= 1 to NIVELES do
    v[n]:= nil;
end;

{ Inserta en la lista manteniendo el orden ascendente por sector }
procedure InsertarOrdenado (var L: lista; p: problema);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= p;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.sector < p.sector) do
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

{ ABB por cantidad de empleados afectados, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; p: problema);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= p;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (p.empleados < a^.dato.empleados) then
    InsertarArbol(a^.HI, p)
  else
    InsertarArbol(a^.HD, p);
end;

procedure InformarVector (v: vectorNiveles);
var
  n: rangoNivel;
  L: lista;
begin
  for n:= 1 to NIVELES do
  begin
    write('  Nivel ', n, ' (sectores):');
    L:= v[n];
    while (L <> nil) do
    begin
      write(' ', L^.dato.sector);
      L:= L^.sig;
    end;
    writeln;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: exactamente 100 llamadas }
procedure CargarLlamadas (var v: vectorNiveles);
var
  i: integer;
  l: llamada;
  p: problema;
begin
  InicializarVector(v);
  for i:= 1 to LLAMADAS do
  begin
    generarLlamada(l);
    p.sector:= l.sector;
    p.empleados:= l.empleados;
    InsertarOrdenado(v[l.nivel], p);
  end;
end;

{ Inciso b: recorre SOLO la lista del nivel N y arma un ABB por empleados }
procedure ArbolDeNivel (v: vectorNiveles; n: rangoNivel; var a: arbol);
var
  L: lista;
begin
  a:= nil;
  L:= v[n];
  while (L <> nil) do
  begin
    InsertarArbol(a, L^.dato);
    L:= L^.sig;
  end;
end;

{ Inciso c: el maximo de la clave es el nodo de mas a la derecha }
function SectorMasAfectados (a: arbol): integer;
begin
  if (a = nil) then
    SectorMasAfectados:= 0                     { nivel sin llamadas }
  else if (a^.HD = nil) then
    SectorMasAfectados:= a^.dato.sector
  else
    SectorMasAfectados:= SectorMasAfectados(a^.HD);
end;


{ ==================== Programa principal ==================== }
var
  v: vectorNiveles;
  a: arbol;
  n, res: integer;
begin
  randomize;

  CargarLlamadas(v);                                          { a }
  writeln('Llamadas por nivel:');
  InformarVector(v);

  write('Ingrese un nivel de importancia (1..5): ');
  readln(n);
  ArbolDeNivel(v, n, a);                                      { b }

  res:= SectorMasAfectados(a);                                { c }
  if (res = 0) then
    writeln('No hay llamadas de nivel ', n)
  else
    writeln('Sector del problema con mas empleados afectados: ', res);
end.