program ApellidoNombre;

{ P06 - Clinica - atenciones y diagnosticos
  Turno F - Tema 2 - 12/09/2023

  Una clínica necesita un sistema para el procesamiento de las atenciones realizadas a
  los pacientes.
  a)  Implementar un módulo que lea información de las atenciones. De cada atención
  se lee: DNI del paciente, número de mes, y código de diagnóstico (1 a 15). La
  lectura finaliza con el mes 0. Se sugiere utilizar el módulo leerAtencion(). El
  módulo debe retornar dos estructuras de datos:
  i.  Una estructura de datos eficiente para la búsqueda por DNI del paciente. Para
  cada DNI debe almacenarse la cantidad total de atenciones recibidas.
  ii.  Otra estructura de datos con la cantidad de atenciones realizadas para cada
  diagnóstico.
  b)  Implementar un módulo que reciba la estructura generada en a) i., dos números de
  DNI y un valor entero x. Este módulo debe retornar la cantidad de pacientes con
  más de x atenciones cuyos DNI están entre los 2 números de DNI recibidos.
  c)  Implementar un módulo recursivo que reciba la estructura generada en a) ii, y
  retorne la cantidad de diagnósticos para los cuales la cantidad de atenciones fue
  cero. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  "Eficiente para la busqueda por DNI" -> ABB por DNI con UN nodo por
         paciente. No pide guardar las atenciones, solo CUANTAS: el nodo tiene
         DNI y contador.
     ii. "Para cada diagnostico" (1..15) -> vector contador [1..15] en 0.
     El corte es mes = 0: se lee primero.
  b) El DNI ES la clave -> poda. "Entre los 2 DNI": no aclara si los incluye;
     se toman INCLUIDOS -> poda con < y >. La cantidad de atenciones NO es la
     clave: en cada paciente del rango se pregunta si su contador es > x.
     Se cuentan PACIENTES (1 por nodo que cumple).
  c) RECURSIVO sobre el vector (por posicion 1..15): cuenta las posiciones
     con valor 0. }

const
  DIMF = 15;

type
  rangoDiag = 1..DIMF;

  atencion = record
               dni: integer;
               mes: integer;
               diagnostico: rangoDiag;
             end;

  { Estructura del inciso a) i }
  infoPaciente = record
                   dni: integer;
                   cant: integer;
                 end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoPaciente;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso a) ii }
  vectorDiag = array [rangoDiag] of integer;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una atencion al azar. Primero el mes, que es el corte. }
procedure leerAtencion (var at: atencion);
begin
  at.mes:= random(13);                         { 0..12: puede salir el 0 }
  if (at.mes <> 0) then
  begin
    at.dni:= random(100) + 1;                  { rango chico para que se repitan }
    at.diagnostico:= random(DIMF) + 1;
  end;
end;

{ ABB por DNI: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; dni: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= dni;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (dni = a^.dato.dni) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (dni < a^.dato.dni) then
    InsertarArbol(a^.HI, dni)
  else
    InsertarArbol(a^.HD, dni);
end;

procedure InicializarVector (var v: vectorDiag);
var
  d: rangoDiag;
begin
  for d:= 1 to DIMF do
    v[d]:= 0;
end;

{ Pacientes con DNI entre d1 y d2 (INCLUIDOS) y mas de x atenciones, con poda }
function ContarEnRango (a: arbol; d1, d2, x: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.dni < d1) then
    ContarEnRango:= ContarEnRango(a^.HD, d1, d2, x)          { muy chico: solo derecha }
  else if (a^.dato.dni > d2) then
    ContarEnRango:= ContarEnRango(a^.HI, d1, d2, x)          { muy grande: solo izquierda }
  else if (a^.dato.cant > x) then
    ContarEnRango:= 1 + ContarEnRango(a^.HI, d1, d2, x) + ContarEnRango(a^.HD, d1, d2, x)
  else
    ContarEnRango:= ContarEnRango(a^.HI, d1, d2, x) + ContarEnRango(a^.HD, d1, d2, x);
end;

{ RECURSIVO sobre el vector: cuenta las posiciones en 0 desde pos hasta 15 }
function ContarCeros (v: vectorDiag; pos: integer): integer;
begin
  if (pos > DIMF) then
    ContarCeros:= 0                                          { caso base }
  else if (v[pos] = 0) then
    ContarCeros:= 1 + ContarCeros(v, pos + 1)
  else
    ContarCeros:= ContarCeros(v, pos + 1);
end;

procedure InformarVector (v: vectorDiag);
var
  d: rangoDiag;
begin
  for d:= 1 to DIMF do
    writeln('  Diagnostico ', d, ': ', v[d], ' atenciones');
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarAtenciones (var a: arbol; var v: vectorDiag);
var
  at: atencion;
begin
  a:= nil;
  InicializarVector(v);
  leerAtencion(at);
  while (at.mes <> 0) do
  begin
    InsertarArbol(a, at.dni);                                  { i }
    v[at.diagnostico]:= v[at.diagnostico] + 1;                 { ii }
    leerAtencion(at);
  end;
end;

{ Inciso b }
function PacientesEnRango (a: arbol; d1, d2, x: integer): integer;
begin
  PacientesEnRango:= ContarEnRango(a, d1, d2, x);
end;

{ Inciso c }
function DiagnosticosSinAtenciones (v: vectorDiag): integer;
begin
  DiagnosticosSinAtenciones:= ContarCeros(v, 1);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorDiag;
  d1, d2, aux, x: integer;
begin
  randomize;

  CargarAtenciones(a, v);                                     { a }
  writeln('Atenciones por diagnostico:');
  InformarVector(v);

  write('Ingrese el primer DNI: ');
  readln(d1);
  write('Ingrese el segundo DNI: ');
  readln(d2);
  if (d1 > d2) then
  begin
    aux:= d1;
    d1:= d2;
    d2:= aux;
  end;
  write('Ingrese el valor x: ');
  readln(x);
  writeln('Pacientes con DNI entre ', d1, ' y ', d2, ' y mas de ', x,
          ' atenciones: ', PacientesEnRango(a, d1, d2, x));   { b }

  writeln('Diagnosticos sin atenciones: ',
          DiagnosticosSinAtenciones(v));                      { c }
end.