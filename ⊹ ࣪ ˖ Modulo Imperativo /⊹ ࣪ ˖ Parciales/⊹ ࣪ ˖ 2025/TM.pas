program ApellidoNombre;

{ P47 - Clinica odontologica - julio 2025
  Turno M - 17/09/2025

  Una clínica odontológica necesita un sistema para el procesamiento de las atenciones
  realizadas a los pacientes en julio de 2025.
  a)  Implementar un módulo que lea información de las atenciones. De cada atención
  se lee: matrícula del odontólogo, dni del paciente, día y diagnóstico (valor entre 1
  y 10). La lectura finaliza con el dni 0. Se sugiere utilizar el módulo leerAtencion().
  El módulo debe retornar un árbol binario de búsqueda ordenado por matrícula del
  odontólogo. Para cada matrícula de odontólogo deben almacenarse las atenciones
  realizadas.
  b)  Implementar un módulo que reciba el árbol generado en a), dos matrículas y un
  valor entero. El módulo debe retornar la cantidad total de atenciones realizadas al
  paciente con DNI igual al valor ingresado por odontólogos con matrículas entre las
  dos matrículas ingresadas (sin incluir).
  c)  Realizar un módulo que reciba el árbol generado en a), y retorne, para cada
  diagnóstico, la cantidad de atenciones realizadas. }

{ DECISIONES:
  a) ABB por matricula con UN nodo por odontologo y la lista de sus atenciones
     (arbol de listas). El corte es dni = 0: se lee primero.
  b) La matricula ES la clave y el rango NO incluye los extremos
     -> poda con <= y >=. El dni NO es la clave: en cada odontologo del rango
     se recorre su lista entera contando las atenciones de ese dni.
  c) El diagnostico NO es la clave -> recorrido COMPLETO del arbol y de cada
     lista. "Para cada diagnostico" (1..10) -> vector contador [1..10] en 0. }

type
  rangoDiag = 1..10;

  atencion = record
               matricula: integer;
               dni: integer;
               dia: integer;
               diagnostico: rangoDiag;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: atencion;
                sig: lista;
              end;

  infoOdontologo = record
                     matricula: integer;
                     atenciones: lista;
                   end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoOdontologo;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso c) }
  vectorDiag = array [rangoDiag] of integer;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una atencion al azar. Primero el dni, que es el corte. }
procedure leerAtencion (var at: atencion);
begin
  at.dni:= random(300);                        { 0..299: puede salir el 0 }
  if (at.dni <> 0) then
  begin
    at.matricula:= random(40) + 1;             { rango chico para que se repitan }
    at.dia:= random(31) + 1;
    at.diagnostico:= random(10) + 1;
  end;
end;

procedure AgregarAdelante (var L: lista; at: atencion);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= at;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por matricula: si existe, agrega la atencion a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega la atencion }
procedure InsertarArbol (var a: arbol; at: atencion);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.matricula:= at.matricula;
    a^.dato.atenciones:= nil;
    AgregarAdelante(a^.dato.atenciones, at);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (at.matricula = a^.dato.matricula) then
    AgregarAdelante(a^.dato.atenciones, at)
  else if (at.matricula < a^.dato.matricula) then
    InsertarArbol(a^.HI, at)
  else
    InsertarArbol(a^.HD, at);
end;

{ Cuenta las atenciones de un dni recorriendo TODA la lista }
function ContarDni (L: lista; dni: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.dni = dni) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarDni:= cant;
end;

{ Matriculas entre m1 y m2 SIN incluirlas, con poda; suma las atenciones del dni }
function ContarEnRango (a: arbol; m1, m2, dni: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.matricula <= m1) then
    ContarEnRango:= ContarEnRango(a^.HD, m1, m2, dni)        { muy chica (o igual): solo derecha }
  else if (a^.dato.matricula >= m2) then
    ContarEnRango:= ContarEnRango(a^.HI, m1, m2, dni)        { muy grande (o igual): solo izquierda }
  else
    ContarEnRango:= ContarDni(a^.dato.atenciones, dni)
                    + ContarEnRango(a^.HI, m1, m2, dni)
                    + ContarEnRango(a^.HD, m1, m2, dni);
end;

procedure InicializarVector (var v: vectorDiag);
var
  d: rangoDiag;
begin
  for d:= 1 to 10 do
    v[d]:= 0;
end;

{ Suma 1 en la posicion del diagnostico de cada atencion de la lista }
procedure ContarLista (L: lista; var v: vectorDiag);
begin
  while (L <> nil) do
  begin
    v[L^.dato.diagnostico]:= v[L^.dato.diagnostico] + 1;
    L:= L^.sig;
  end;
end;

{ Recorrido COMPLETO del arbol (el diagnostico no es la clave) }
procedure ContarArbol (a: arbol; var v: vectorDiag);
begin
  if (a <> nil) then
  begin
    ContarArbol(a^.HI, v);
    ContarLista(a^.dato.atenciones, v);
    ContarArbol(a^.HD, v);
  end;
end;

procedure InformarVector (v: vectorDiag);
var
  d: rangoDiag;
begin
  for d:= 1 to 10 do
    writeln('  Diagnostico ', d, ': ', v[d], ' atenciones');
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarAtenciones (var a: arbol);
var
  at: atencion;
begin
  a:= nil;
  leerAtencion(at);
  while (at.dni <> 0) do
  begin
    InsertarArbol(a, at);
    leerAtencion(at);
  end;
end;

{ Inciso b }
function AtencionesDelPaciente (a: arbol; m1, m2, dni: integer): integer;
begin
  AtencionesDelPaciente:= ContarEnRango(a, m1, m2, dni);
end;

{ Inciso c }
procedure AtencionesPorDiagnostico (a: arbol; var v: vectorDiag);
begin
  InicializarVector(v);
  ContarArbol(a, v);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorDiag;
  m1, m2, aux, dni: integer;
begin
  randomize;

  CargarAtenciones(a);                                        { a }

  write('Ingrese la primera matricula: ');
  readln(m1);
  write('Ingrese la segunda matricula: ');
  readln(m2);
  if (m1 > m2) then
  begin
    aux:= m1;
    m1:= m2;
    m2:= aux;
  end;
  write('Ingrese el dni del paciente: ');
  readln(dni);
  writeln('Atenciones del paciente ', dni, ' con matriculas entre ', m1, ' y ', m2,
          ' (sin incluirlas): ', AtencionesDelPaciente(a, m1, m2, dni));   { b }

  AtencionesPorDiagnostico(a, v);                             { c }
  writeln('Atenciones por diagnostico:');
  InformarVector(v);
end.