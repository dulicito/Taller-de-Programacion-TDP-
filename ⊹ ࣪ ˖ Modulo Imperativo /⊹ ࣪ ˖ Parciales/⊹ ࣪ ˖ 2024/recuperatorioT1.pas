program ApellidoNombre;

{ P33 - Facultad - resultados de finales
  Recuperatorio - Tema 1 - 06/12/2024

  Una facultad requiere procesar los resultados de cada final rendido por sus
  estudiantes.
  a)  Implementar un módulo que lea resultados de exámenes finales. De cada
  resultado se lee: legajo del estudiante, código de la materia (entre 101 y 135),
  mes, año y nota. La lectura finaliza con el código de materia 0. Se sugiere utilizar
  el módulo leer_resultado(). El módulo debe retornar dos estructuras:
  i.  Un árbol binario de búsqueda ordenado por legajo del estudiante. En el árbol,
  para cada legajo del estudiante se debe almacenar una lista con código de
  materia, mes, año y nota.
  ii.  Un vector que almacene la cantidad de aplazos que posee cada materia.
  b)  Implementar un módulo que reciba el árbol generado en i) y un legajo del
  estudiante. El módulo debe retornar el promedio sin aplazos (se aprueba con nota
  4 o superior) para el legajo recibido.
  c)  Implementar un módulo recursivo que reciba el vector generado en ii). El módulo
  debe retornar el código de materia con mayor cantidad de aplazos. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por legajo con UN nodo por estudiante y la lista de sus finales
         (arbol de listas). En la lista va lo que pide: materia, mes, anio y nota.
     ii. Vector contador [101..135] (el indice ES el codigo de materia), en 0
         antes de leer. Si la nota es menor a 4, es aplazo: suma 1 en su materia.
     El corte es codigo de materia = 0: se lee primero. Por eso el campo materia
     del registro leido es integer (el 0 no entra en 101..135).
  b) El legajo ES la clave -> se busca por un solo camino. La nota NO es la
     clave: se recorre la lista entera de ese estudiante sumando y contando
     solo las notas >= 4. Promedio = suma / cantidad (real).
     Si el legajo no existe o no tiene aprobados, devuelve 0 (evita dividir por 0).
  c) RECURSIVO sobre el vector (por posicion 101..135). El maximo se lleva en dos
     parametros var (cantidad y codigo) y una funcion del inciso devuelve solo
     el codigo de materia. }

type
  rangoMateria = 101..135;

  { Lo que se lee }
  resultado = record
                legajo: integer;
                materia: integer;              { integer: tiene que poder valer 0 }
                mes: integer;
                anio: integer;
                nota: integer;
              end;

  { Lo que se guarda en la lista }
  examen = record
            materia: rangoMateria;
            mes: integer;
            anio: integer;
            nota: integer;
          end;

  lista = ^nodoLista;
  nodoLista = record
                dato: examen;
                sig: lista;
              end;

  infoEstudiante = record
                     legajo: integer;
                     finales: lista;
                   end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoEstudiante;
                HI: arbol;
                HD: arbol;
              end;

  vectorAplazos = array [rangoMateria] of integer;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un resultado al azar. Primero la materia, que es el corte. }
procedure leer_resultado (var r: resultado);
var
  x: integer;
begin
  x:= random(36);                              { 0..35: puede salir el 0 }
  if (x = 0) then
    r.materia:= 0
  else
  begin
    r.materia:= x + 100;                       { 101..135 }
    r.legajo:= random(200) + 1;                { rango chico para que se repitan }
    r.mes:= random(12) + 1;
    r.anio:= random(10) + 2015;
    r.nota:= random(10) + 1;                   { 1..10 }
  end;
end;

procedure AgregarAdelante (var L: lista; f: examen);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= f;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por legajo: si existe, agrega el final a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega el final }
procedure InsertarArbol (var a: arbol; legajo: integer; f: examen);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.legajo:= legajo;
    a^.dato.finales:= nil;
    AgregarAdelante(a^.dato.finales, f);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (legajo = a^.dato.legajo) then
    AgregarAdelante(a^.dato.finales, f)
  else if (legajo < a^.dato.legajo) then
    InsertarArbol(a^.HI, legajo, f)
  else
    InsertarArbol(a^.HD, legajo, f);
end;

procedure InicializarVector (var v: vectorAplazos);
var
  m: rangoMateria;
begin
  for m:= 101 to 135 do
    v[m]:= 0;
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

{ Promedio de las notas >= 4 recorriendo TODA la lista (0 si no hay aprobados) }
function PromedioLista (L: lista): real;
var
  suma, cant: integer;
begin
  suma:= 0;
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.nota >= 4) then
    begin
      suma:= suma + L^.dato.nota;
      cant:= cant + 1;
    end;
    L:= L^.sig;
  end;
  if (cant = 0) then
    PromedioLista:= 0
  else
    PromedioLista:= suma / cant;
end;

{ RECURSIVO sobre el vector: desde la posicion pos hasta 135,
  actualiza el maximo (cantidad y codigo de materia) }
procedure MaximoRecursivo (v: vectorAplazos; pos: integer; var maxCant, maxCod: integer);
begin
  if (pos <= 135) then
  begin
    if (v[pos] > maxCant) then
    begin
      maxCant:= v[pos];
      maxCod:= pos;
    end;
    MaximoRecursivo(v, pos + 1, maxCant, maxCod);
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarResultados (var a: arbol; var v: vectorAplazos);
var
  r: resultado;
  f: examen;
begin
  a:= nil;
  InicializarVector(v);
  leer_resultado(r);
  while (r.materia <> 0) do
  begin
    f.materia:= r.materia;
    f.mes:= r.mes;
    f.anio:= r.anio;
    f.nota:= r.nota;
    InsertarArbol(a, r.legajo, f);                         { i }
    if (r.nota < 4) then
      v[r.materia]:= v[r.materia] + 1;                     { ii }
    leer_resultado(r);
  end;
end;

{ Inciso b }
function PromedioSinAplazos (a: arbol; legajo: integer): real;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, legajo);
  if (nodo = nil) then
    PromedioSinAplazos:= 0
  else
    PromedioSinAplazos:= PromedioLista(nodo^.dato.finales);
end;

{ Inciso c }
function MateriaMasAplazos (v: vectorAplazos): integer;
var
  maxCant, maxCod: integer;
begin
  maxCant:= -1;
  maxCod:= 0;
  MaximoRecursivo(v, 101, maxCant, maxCod);
  MateriaMasAplazos:= maxCod;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorAplazos;
  legajo: integer;
begin
  randomize;

  CargarResultados(a, v);                                     { a }

  write('Ingrese un legajo: ');
  readln(legajo);
  writeln('Promedio sin aplazos del legajo ', legajo, ': ',
          PromedioSinAplazos(a, legajo):0:2);                 { b }

  writeln('Materia con mas aplazos: ', MateriaMasAplazos(v)); { c }
end.