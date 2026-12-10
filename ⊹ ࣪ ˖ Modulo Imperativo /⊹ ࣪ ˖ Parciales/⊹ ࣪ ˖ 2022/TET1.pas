program ApellidoNombre;

{ P01 - Facultad de Informatica - finales de alumnos
  Turno E - Tema 1 - 14/09/2022

  Código provisto (cortado): rangoNumeros = 1..7000; rangoMaterias = 300..356;
  rangoNotas = 1..10 [el enunciado dice 0 a 10].
  La Facultad de Informática desea procesar la información de los finales rendidos por
  sus alumnos. De cada alumno se conoce el número de alumno (entre 1 y 7000), el
  código de materia (entre 300 y 356) y nota de finales (entre 0 y 10).
  a)  Realizar un módulo que lea la información de los finales y retorne una estructura
  de datos agrupada por número de alumno con todas las notas de los finales
  rendidos por cada uno de los alumnos. La lectura finaliza con el número de
  alumno 0. Se sugiere utilizar el módulo leerRegistro().
  b)  Realizar un módulo recursivo que reciba la estructura generada en el inciso a), y
  retorne una nueva estructura que contenga el promedio de cada alumno.
  c)  Realizar un módulo que reciba la estructura generada en inciso b) y retorne la
  misma estructura con la información ordenada por promedio. }

{ DECISIONES:
  La nota se toma de 0 a 10, como dice el enunciado (el codigo provisto dice
  1..10, lo que no permitiria notas 0).
  a) "Agrupada por numero de alumno" y el numero va de 1 a 7000 -> vector
     [1..7000] de listas: en la posicion n esta la lista de notas del alumno n
     (acceso directo, sin buscar). Las 7000 listas en nil ANTES de leer.
     El corte es numero de alumno = 0: se lee primero (por eso el campo del
     registro leido es integer: el 0 no entra en 1..7000).
  b) RECURSIVO sobre el vector (posicion 1..7000). Solo tienen promedio los
     alumnos que rindieron algo (lista no vacia) -> la nueva estructura es un
     vector [1..7000] de registros (alumno, promedio) con DIMENSION LOGICA.
     El vector de a) se pasa por referencia (var) para no copiar 7000
     punteros en cada una de las 7000 llamadas recursivas.
  c) Ordenacion por insercion del vector de b) por promedio. El enunciado no
     dice el sentido: se ordena de MENOR a MAYOR. Se usa la dimension logica,
     no la fisica. }

const
  DIMF = 7000;

type
  rangoNumeros  = 1..DIMF;
  rangoMaterias = 300..356;
  rangoNotas    = 0..10;

  { Lo que se lee }
  registro = record
               alumno: integer;                { integer: tiene que poder valer 0 }
               materia: rangoMaterias;
               nota: rangoNotas;
             end;

  { Estructura del inciso a) }
  listaNotas = ^nodoNota;
  nodoNota = record
               nota: rangoNotas;
               sig: listaNotas;
             end;

  vectorAlumnos = array [rangoNumeros] of listaNotas;

  { Estructura del inciso b) }
  alumnoProm = record
                 alumno: rangoNumeros;
                 promedio: real;
               end;

  vectorPromedios = array [rangoNumeros] of alumnoProm;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un final al azar. Primero el numero de alumno, que es el corte. }
procedure leerRegistro (var r: registro);
begin
  r.alumno:= random(60);                       { 0..59: puede salir el 0; rango
                                                 chico para que se repitan }
  if (r.alumno <> 0) then
  begin
    r.materia:= random(57) + 300;              { 300..356 }
    r.nota:= random(11);                       { 0..10 }
  end;
end;

procedure InicializarVector (var v: vectorAlumnos);
var
  i: rangoNumeros;
begin
  for i:= 1 to DIMF do
    v[i]:= nil;
end;

procedure AgregarAdelante (var L: listaNotas; nota: rangoNotas);
var
  nuevo: listaNotas;
begin
  new(nuevo);
  nuevo^.nota:= nota;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Promedio de las notas de una lista NO vacia }
function PromedioLista (L: listaNotas): real;
var
  suma, cant: integer;
begin
  suma:= 0;
  cant:= 0;
  while (L <> nil) do
  begin
    suma:= suma + L^.nota;
    cant:= cant + 1;
    L:= L^.sig;
  end;
  PromedioLista:= suma / cant;
end;

{ RECURSIVO sobre el vector: desde la posicion pos hasta 7000, agrega al
  vector de promedios cada alumno que tiene notas }
procedure GenerarRecursivo (var v: vectorAlumnos; pos: integer;
                            var vp: vectorPromedios; var dimL: integer);
begin
  if (pos <= DIMF) then
  begin
    if (v[pos] <> nil) then                    { solo los que rindieron }
    begin
      dimL:= dimL + 1;
      vp[dimL].alumno:= pos;
      vp[dimL].promedio:= PromedioLista(v[pos]);
    end;
    GenerarRecursivo(v, pos + 1, vp, dimL);
  end;
end;

{ Ordenacion por INSERCION por promedio, de MENOR a MAYOR (usa la dimL) }
procedure OrdenarPorPromedio (var vp: vectorPromedios; dimL: integer);
var
  i, j: integer;
  act: alumnoProm;
begin
  for i:= 2 to dimL do
  begin
    act:= vp[i];
    j:= i - 1;
    while (j > 0) and (vp[j].promedio > act.promedio) do     { > : ascendente }
    begin
      vp[j + 1]:= vp[j];
      j:= j - 1;
    end;
    vp[j + 1]:= act;
  end;
end;

procedure InformarPromedios (vp: vectorPromedios; dimL: integer);
var
  i: integer;
begin
  for i:= 1 to dimL do
    writeln('  Alumno ', vp[i].alumno, ': ', vp[i].promedio:0:2);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarFinales (var v: vectorAlumnos);
var
  r: registro;
begin
  InicializarVector(v);
  leerRegistro(r);
  while (r.alumno <> 0) do
  begin
    AgregarAdelante(v[r.alumno], r.nota);
    leerRegistro(r);
  end;
end;

{ Inciso b }
procedure GenerarPromedios (var v: vectorAlumnos; var vp: vectorPromedios;
                            var dimL: integer);
begin
  dimL:= 0;
  GenerarRecursivo(v, 1, vp, dimL);
end;

{ Inciso c }
procedure OrdenarPromedios (var vp: vectorPromedios; dimL: integer);
begin
  OrdenarPorPromedio(vp, dimL);
end;


{ ==================== Programa principal ==================== }
var
  v: vectorAlumnos;
  vp: vectorPromedios;
  dimL: integer;
begin
  randomize;

  CargarFinales(v);                                           { a }

  GenerarPromedios(v, vp, dimL);                              { b }
  writeln('Promedios (', dimL, ' alumnos):');
  InformarPromedios(vp, dimL);

  OrdenarPromedios(vp, dimL);                                 { c }
  writeln('Promedios ordenados de menor a mayor:');
  InformarPromedios(vp, dimL);
end.