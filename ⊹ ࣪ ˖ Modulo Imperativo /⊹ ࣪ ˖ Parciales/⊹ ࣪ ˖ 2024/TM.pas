program ApellidoNombre;

{ P22 - Clinica - medicos y diagnosticos
  Turno M - 09/09/2024

  Una clínica necesita un sistema para el procesamiento de las atenciones realizadas a
  los pacientes en julio de 2024.
  a)  Implementar un módulo que lea la información de las atenciones. De cada
  atención se lee: matrícula del médico, dni del paciente, día y diagnóstico (valor
  entre A y F). La lectura finaliza con el dni 0. Se sugiere utilizar el módulo
  leerAtencion(). El módulo debe retornar dos estructuras:
  i.  Un árbol binario de búsqueda ordenado por matrícula del médico. Para cada
  matrícula de médico debe almacenarse la cantidad de atenciones realizadas.
  ii.  Un vector que almacene en cada posición el tipo del género [sic: diagnóstico] y
  la lista de los DNI de pacientes atendidos con ese diagnóstico.
  b)  Implementar un módulo que reciba el árbol generado en a), una matrícula y
  retorne la cantidad total de atenciones realizadas por los médicos con matrícula
  superior a la matrícula ingresada.
  c)  Realizar un módulo recursivo que reciba el vector generado en a) y retorne el
  diagnóstico con mayor cantidad de pacientes atendidos. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por matricula con UN nodo por medico. No pide guardar las
         atenciones, solo CUANTAS: el nodo tiene matricula y un contador.
         Si la matricula ya existe, se suma 1; si no, se crea con 1.
     ii. Vector indexado por el diagnostico ['A'..'F'] (char). Cada posicion
         es un registro con el diagnostico y la lista de DNI. Antes de leer,
         cada posicion guarda su letra y la lista en nil.
     El corte es dni = 0: se lee primero.
  b) La matricula ES la clave y se pide "superior" (un solo extremo, sin
     incluirlo) -> poda de un lado: si la matricula del nodo es <= a la
     ingresada, solo se baja por HD. Se suman los contadores de los que cumplen.
  c) RECURSIVO sobre el vector, avanzando de letra en letra con succ.
     La cantidad de pacientes de un diagnostico = cantidad de nodos de su
     lista de DNI. El maximo se lleva en dos parametros var (cantidad y
     diagnostico) y una funcion del inciso devuelve solo el diagnostico. }

type
  rangoDiag = 'A'..'F';

  atencion = record
               matricula: integer;
               dni: integer;
               dia: integer;
               diagnostico: rangoDiag;
             end;

  { Arbol del inciso a) i }
  infoMedico = record
                 matricula: integer;
                 cant: integer;
               end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoMedico;
                HI: arbol;
                HD: arbol;
              end;

  { Vector del inciso a) ii }
  listaDni = ^nodoDni;
  nodoDni = record
              dni: integer;
              sig: listaDni;
            end;

  infoDiag = record
               diagnostico: char;
               dnis: listaDni;
             end;

  vectorDiag = array [rangoDiag] of infoDiag;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una atencion al azar. Primero el dni, que es el corte. }
procedure leerAtencion (var at: atencion);
begin
  at.dni:= random(300);                        { 0..299: puede salir el 0 }
  if (at.dni <> 0) then
  begin
    at.matricula:= random(50) + 1;             { rango chico para que se repitan }
    at.dia:= random(31) + 1;
    at.diagnostico:= chr(ord('A') + random(6));    { 'A'..'F' }
  end;
end;

{ ABB por matricula: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; mat: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.matricula:= mat;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (mat = a^.dato.matricula) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (mat < a^.dato.matricula) then
    InsertarArbol(a^.HI, mat)
  else
    InsertarArbol(a^.HD, mat);
end;

procedure AgregarAdelante (var L: listaDni; dni: integer);
var
  nuevo: listaDni;
begin
  new(nuevo);
  nuevo^.dni:= dni;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Cada posicion guarda su letra y la lista vacia }
procedure InicializarVector (var v: vectorDiag);
var
  c: rangoDiag;
begin
  for c:= 'A' to 'F' do
  begin
    v[c].diagnostico:= c;
    v[c].dnis:= nil;
  end;
end;

{ Suma las atenciones de los medicos con matricula > mat, con poda de un lado }
function SumarMayores (a: arbol; mat: integer): integer;
begin
  if (a = nil) then
    SumarMayores:= 0
  else if (a^.dato.matricula <= mat) then
    SumarMayores:= SumarMayores(a^.HD, mat)          { no cumple: solo derecha }
  else
    SumarMayores:= a^.dato.cant + SumarMayores(a^.HI, mat) + SumarMayores(a^.HD, mat);
end;

{ Cantidad de elementos de una lista de DNI }
function ContarLista (L: listaDni): integer;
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

{ RECURSIVO sobre el vector: desde la letra pos hasta 'F',
  actualiza el maximo (cantidad y diagnostico) }
procedure MaximoRecursivo (v: vectorDiag; pos: char; var maxCant: integer; var maxDiag: char);
var
  cant: integer;
begin
  if (pos <= 'F') then
  begin
    cant:= ContarLista(v[pos].dnis);
    if (cant > maxCant) then
    begin
      maxCant:= cant;
      maxDiag:= v[pos].diagnostico;
    end;
    MaximoRecursivo(v, succ(pos), maxCant, maxDiag);   { siguiente letra }
  end;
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
  while (at.dni <> 0) do
  begin
    InsertarArbol(a, at.matricula);                            { i }
    AgregarAdelante(v[at.diagnostico].dnis, at.dni);           { ii }
    leerAtencion(at);
  end;
end;

{ Inciso b }
function AtencionesMayores (a: arbol; mat: integer): integer;
begin
  AtencionesMayores:= SumarMayores(a, mat);
end;

{ Inciso c }
function DiagnosticoMasPacientes (v: vectorDiag): char;
var
  maxCant: integer;
  maxDiag: char;
begin
  maxCant:= -1;
  maxDiag:= ' ';
  MaximoRecursivo(v, 'A', maxCant, maxDiag);
  DiagnosticoMasPacientes:= maxDiag;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorDiag;
  mat: integer;
begin
  randomize;

  CargarAtenciones(a, v);                                     { a }

  write('Ingrese una matricula: ');
  readln(mat);
  writeln('Atenciones de medicos con matricula mayor a ', mat, ': ',
          AtencionesMayores(a, mat));                         { b }

  writeln('Diagnostico con mas pacientes: ',
          DiagnosticoMasPacientes(v));                        { c }
end.