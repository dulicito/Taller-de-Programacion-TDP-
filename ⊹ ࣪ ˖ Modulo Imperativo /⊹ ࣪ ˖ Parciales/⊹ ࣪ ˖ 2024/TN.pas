program ApellidoNombre;

{ P23 - Clinica - atenciones 2023 por mes
  Turno N - 09/09/2024

  Una clínica necesita un sistema para el procesamiento de las atenciones realizadas a
  los pacientes durante el año 2023.
  a)  Implementar un módulo que lea la información de las atenciones y retorne un
  vector donde se almacenen las atenciones agrupadas por mes. Las atenciones de
  cada mes deben quedar almacenadas en un árbol binario de búsqueda ordenado
  por DNI del paciente y sólo deben almacenarse dni del paciente y código de
  diagnóstico. De cada atención se lee: matrícula del médico, DNI del paciente, mes
  y diagnóstico (valor entre L y P). La lectura finaliza con matrícula 0.
  b)  Implementar un módulo recursivo que reciba el vector generado en a) y retorne el
  mes con mayor cantidad de atenciones.
  c)  Implementar un módulo que reciba el vector generado en a) y un DNI de paciente,
  y retorne si fue atendido o no, el paciente con el DNI ingresado. }

{ DECISIONES:
  a) "Agrupadas por mes" (1..12) -> vector [1..12] de arboles. Cada arbol es un
     ABB por DNI con UNA atencion por nodo; los DNI repetidos van a la derecha.
     "Solo deben almacenarse dni y diagnostico" -> el nodo guarda un registro
     con esos dos campos (no la matricula ni el mes). Las 12 posiciones en nil
     ANTES de leer. El corte es matricula = 0: se lee primero.
  b) RECURSIVO sobre el vector (por posicion 1..12). La cantidad de atenciones
     de un mes = cantidad de nodos de su arbol (recorrido completo). El maximo
     se lleva en dos parametros var (cantidad y mes) y una funcion del inciso
     devuelve solo el mes.
  c) No se da un mes: el paciente puede estar en cualquiera de los 12 arboles.
     En cada arbol el DNI ES la clave -> se busca por un solo camino.
     Se recorren los meses con while y se corta apenas se lo encuentra. }

type
  rangoMes = 1..12;
  rangoDiag = 'L'..'P';

  { Lo que se lee }
  atencion = record
               matricula: integer;
               dni: integer;
               mes: rangoMes;
               diagnostico: rangoDiag;
             end;

  { Lo que se guarda en el arbol }
  datoArbol = record
                dni: integer;
                diagnostico: rangoDiag;
              end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: datoArbol;
                HI: arbol;
                HD: arbol;
              end;

  vectorMeses = array [rangoMes] of arbol;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una atencion al azar. Primero la matricula, que es el corte. }
procedure leerAtencion (var at: atencion);
begin
  at.matricula:= random(100);                  { 0..99: puede salir el 0 }
  if (at.matricula <> 0) then
  begin
    at.dni:= random(300) + 1;                  { rango chico para que se repitan }
    at.mes:= random(12) + 1;
    at.diagnostico:= chr(ord('L') + random(5));    { 'L'..'P' }
  end;
end;

procedure InicializarVector (var v: vectorMeses);
var
  m: rangoMes;
begin
  for m:= 1 to 12 do
    v[m]:= nil;
end;

{ ABB por DNI, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; d: datoArbol);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= d;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (d.dni < a^.dato.dni) then
    InsertarArbol(a^.HI, d)
  else
    InsertarArbol(a^.HD, d);
end;

{ Cantidad de nodos del arbol (recorrido completo) }
function Contar (a: arbol): integer;
begin
  if (a = nil) then
    Contar:= 0
  else
    Contar:= 1 + Contar(a^.HI) + Contar(a^.HD);
end;

{ RECURSIVO sobre el vector: desde la posicion pos hasta 12,
  actualiza el maximo (cantidad y mes) }
procedure MaximoRecursivo (v: vectorMeses; pos: integer; var maxCant, maxMes: integer);
var
  cant: integer;
begin
  if (pos <= 12) then
  begin
    cant:= Contar(v[pos]);
    if (cant > maxCant) then
    begin
      maxCant:= cant;
      maxMes:= pos;
    end;
    MaximoRecursivo(v, pos + 1, maxCant, maxMes);
  end;
end;

{ Busca un DNI bajando por un solo camino }
function Buscar (a: arbol; dni: integer): boolean;
begin
  if (a = nil) then
    Buscar:= false
  else if (dni = a^.dato.dni) then
    Buscar:= true
  else if (dni < a^.dato.dni) then
    Buscar:= Buscar(a^.HI, dni)
  else
    Buscar:= Buscar(a^.HD, dni);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarAtenciones (var v: vectorMeses);
var
  at: atencion;
  d: datoArbol;
begin
  InicializarVector(v);
  leerAtencion(at);
  while (at.matricula <> 0) do
  begin
    d.dni:= at.dni;
    d.diagnostico:= at.diagnostico;
    InsertarArbol(v[at.mes], d);
    leerAtencion(at);
  end;
end;

{ Inciso b }
function MesMasAtenciones (v: vectorMeses): integer;
var
  maxCant, maxMes: integer;
begin
  maxCant:= -1;
  maxMes:= 0;
  MaximoRecursivo(v, 1, maxCant, maxMes);
  MesMasAtenciones:= maxMes;
end;

{ Inciso c }
function FueAtendido (v: vectorMeses; dni: integer): boolean;
var
  m: integer;
  encontre: boolean;
begin
  encontre:= false;
  m:= 1;
  while (m <= 12) and (not encontre) do
  begin
    encontre:= Buscar(v[m], dni);
    m:= m + 1;
  end;
  FueAtendido:= encontre;
end;


{ ==================== Programa principal ==================== }
var
  v: vectorMeses;
  dni: integer;
begin
  randomize;

  CargarAtenciones(v);                                        { a }

  writeln('Mes con mas atenciones: ', MesMasAtenciones(v));   { b }

  write('Ingrese un DNI: ');
  readln(dni);
  if FueAtendido(v, dni) then                                 { c }
    writeln('El paciente ', dni, ' fue atendido')
  else
    writeln('El paciente ', dni, ' NO fue atendido');
end.