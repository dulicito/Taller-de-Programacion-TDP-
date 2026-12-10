program ApellidoNombre;

{ Practica Arboles - Ejercicio 5 - Veterinaria

  5. Una veterinaria desea procesar la información de las consultas realizadas durante el año.
  De cada consulta se conoce: número de consulta, número de historia clínica de la mascota,
  fecha, tipo de consulta y costo de la consulta. La lectura de las consultas finaliza cuando se
  ingresa el número de consulta -1.
  Implementar un programa que invoque a los siguientes módulos y compruebe el correcto
  funcionamiento del mismo.
  a. Un módulo que retorne la información de las historias clínicas en un árbol binario de
  búsqueda ordenado por número de historia clínica. Para cada historia clínica se debe
  almacenar una lista con las consultas realizadas a la mascota correspondiente.
  b. Un módulo que imprima recursivamente todas las historias clínicas en orden creciente
  de número.
  c. Un módulo que reciba el árbol y retorne el número de historia clínica con mayor
  cantidad de consultas.
  d. Un módulo que reciba el árbol y un número de historia clínica. Debe retornar la
  cantidad total de consultas realizadas a dicha mascota. En caso
  e. Un módulo que reciba el árbol y un valor de costo. Debe retornar la cantidad de
  consultas cuyo costo supera el valor recibido.
  f. Un módulo que reciba el árbol y dos números de historia clínica. Debe retornar el costo
  total de las consultas correspondientes a las historias clínicas comprendidas entre
  ambos números, inclusive.
  g. Un módulo que reciba el árbol y genere una nueva estructura ordenada por número de
  historia clínica, donde cada historia aparezca una única vez junto con el costo total
  acumulado de sus consultas. }

{ DECISIONES:
  El tipo de consulta se representa con un codigo entero (1..5): el enunciado
  no da los valores y solo se usan integer, real, char y boolean.
  a) ABB por historia clinica (HC) con UN nodo por HC y la lista de sus
     consultas (arbol de listas). En la lista NO va la HC (ya esta en el nodo).
     La fecha es un registro (dia, mes, anio). El corte es consulta = -1.
  b) Recorrido EN ORDEN (HI - nodo - HD): imprime las HC de menor a mayor.
  c) Se compara la cantidad de consultas de TODAS las HC -> recorrido
     COMPLETO con el maximo en dos parametros var (cantidad y HC).
  d) La HC ES la clave -> se busca por un solo camino y se cuenta su lista.
     El enunciado esta cortado ("En caso..."): se asume que si la HC no
     existe se retorna 0.
  e) El costo NO es la clave -> recorrido COMPLETO de arbol y listas, contando
     las consultas con costo > valor ("supera" = estrictamente mayor).
  f) La HC ES la clave y el rango es INCLUSIVE -> poda con < y >, sumando los
     costos de toda la lista de cada HC del rango.
  g) Lista ordenada por HC con (HC, costo total): recorrido HD - nodo - HI y
     agregar adelante -> queda de menor a mayor. }

type
  fecha = record
            dia: integer;
            mes: integer;
            anio: integer;
          end;

  { Lo que se lee }
  consultaLeida = record
                    numero: integer;
                    hc: integer;
                    fec: fecha;
                    tipo: integer;
                    costo: real;
                  end;

  { Lo que se guarda en la lista (sin la HC) }
  consulta = record
               numero: integer;
               fec: fecha;
               tipo: integer;
               costo: real;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: consulta;
                sig: lista;
              end;

  infoHC = record
             hc: integer;
             consultas: lista;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoHC;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso g) }
  hcCosto = record
              hc: integer;
              total: real;
            end;

  listaCostos = ^nodoCosto;
  nodoCosto = record
                dato: hcCosto;
                sig: listaCostos;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una consulta al azar. Primero el numero, que es el corte. }
procedure leerConsulta (var c: consultaLeida);
begin
  c.numero:= random(300) - 1;                  { -1..298: puede salir el -1 }
  if (c.numero <> -1) then
  begin
    c.hc:= random(40) + 1;                     { rango chico para que se repitan }
    c.fec.dia:= random(28) + 1;
    c.fec.mes:= random(12) + 1;
    c.fec.anio:= 2025;
    c.tipo:= random(5) + 1;
    c.costo:= random(50000) / 100 + 5000;
  end;
end;

procedure AgregarAdelante (var L: lista; c: consulta);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= c;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por HC }
procedure InsertarArbol (var a: arbol; hc: integer; c: consulta);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.hc:= hc;
    a^.dato.consultas:= nil;
    AgregarAdelante(a^.dato.consultas, c);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (hc = a^.dato.hc) then
    AgregarAdelante(a^.dato.consultas, c)
  else if (hc < a^.dato.hc) then
    InsertarArbol(a^.HI, hc, c)
  else
    InsertarArbol(a^.HD, hc, c);
end;

{ Cantidad de elementos de una lista }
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

{ Cantidad de consultas de una lista con costo > valor }
function ContarCaras (L: lista; valor: real): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.costo > valor) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarCaras:= cant;
end;

{ Suma los costos de una lista }
function SumarCostos (L: lista): real;
var
  total: real;
begin
  total:= 0;
  while (L <> nil) do
  begin
    total:= total + L^.dato.costo;
    L:= L^.sig;
  end;
  SumarCostos:= total;
end;

{ Busca una HC bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; hc: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (hc = a^.dato.hc) then
    Buscar:= a
  else if (hc < a^.dato.hc) then
    Buscar:= Buscar(a^.HI, hc)
  else
    Buscar:= Buscar(a^.HD, hc);
end;

{ Recorrido COMPLETO: actualiza la HC con mas consultas }
procedure MaximoArbol (a: arbol; var maxCant, maxHC: integer);
var
  cant: integer;
begin
  if (a <> nil) then
  begin
    MaximoArbol(a^.HI, maxCant, maxHC);
    cant:= ContarLista(a^.dato.consultas);
    if (cant > maxCant) then
    begin
      maxCant:= cant;
      maxHC:= a^.dato.hc;
    end;
    MaximoArbol(a^.HD, maxCant, maxHC);
  end;
end;

procedure AgregarAdelanteCosto (var L: listaCostos; hc: integer; total: real);
var
  nuevo: listaCostos;
begin
  new(nuevo);
  nuevo^.dato.hc:= hc;
  nuevo^.dato.total:= total;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Recorrido HD - nodo - HI con agregar adelante: lista de menor a mayor HC }
procedure ArmarCostos (a: arbol; var L: listaCostos);
begin
  if (a <> nil) then
  begin
    ArmarCostos(a^.HD, L);
    AgregarAdelanteCosto(L, a^.dato.hc, SumarCostos(a^.dato.consultas));
    ArmarCostos(a^.HI, L);
  end;
end;

procedure InformarCostos (L: listaCostos);
begin
  while (L <> nil) do
  begin
    writeln('  HC ', L^.dato.hc, ': $', L^.dato.total:0:2);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarConsultas (var a: arbol);
var
  cl: consultaLeida;
  c: consulta;
begin
  a:= nil;
  leerConsulta(cl);
  while (cl.numero <> -1) do
  begin
    c.numero:= cl.numero;
    c.fec:= cl.fec;
    c.tipo:= cl.tipo;
    c.costo:= cl.costo;
    InsertarArbol(a, cl.hc, c);
    leerConsulta(cl);
  end;
end;

{ Inciso b: recorrido EN ORDEN (creciente) }
procedure ImprimirHC (a: arbol);
begin
  if (a <> nil) then
  begin
    ImprimirHC(a^.HI);
    writeln('  HC ', a^.dato.hc);
    ImprimirHC(a^.HD);
  end;
end;

{ Inciso c }
function HCMasConsultas (a: arbol): integer;
var
  maxCant, maxHC: integer;
begin
  maxCant:= -1;
  maxHC:= 0;
  MaximoArbol(a, maxCant, maxHC);
  HCMasConsultas:= maxHC;
end;

{ Inciso d }
function ConsultasDeHC (a: arbol; hc: integer): integer;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, hc);
  if (nodo = nil) then
    ConsultasDeHC:= 0
  else
    ConsultasDeHC:= ContarLista(nodo^.dato.consultas);
end;

{ Inciso e: recorrido COMPLETO }
function ConsultasCaras (a: arbol; valor: real): integer;
begin
  if (a = nil) then
    ConsultasCaras:= 0
  else
    ConsultasCaras:= ContarCaras(a^.dato.consultas, valor)
                     + ConsultasCaras(a^.HI, valor)
                     + ConsultasCaras(a^.HD, valor);
end;

{ Inciso f: HC entre h1 y h2 (INCLUSIVE), con poda }
function CostoEnRango (a: arbol; h1, h2: integer): real;
begin
  if (a = nil) then
    CostoEnRango:= 0
  else if (a^.dato.hc < h1) then
    CostoEnRango:= CostoEnRango(a^.HD, h1, h2)               { muy chica: solo derecha }
  else if (a^.dato.hc > h2) then
    CostoEnRango:= CostoEnRango(a^.HI, h1, h2)               { muy grande: solo izquierda }
  else
    CostoEnRango:= SumarCostos(a^.dato.consultas)
                   + CostoEnRango(a^.HI, h1, h2)
                   + CostoEnRango(a^.HD, h1, h2);
end;

{ Inciso g }
procedure GenerarCostos (a: arbol; var L: listaCostos);
begin
  L:= nil;
  ArmarCostos(a, L);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: listaCostos;
  hc, h1, h2, aux: integer;
  valor: real;
begin
  randomize;

  CargarConsultas(a);                                         { a }

  writeln('Historias clinicas en orden:');
  ImprimirHC(a);                                              { b }

  writeln('HC con mas consultas: ', HCMasConsultas(a));       { c }

  write('Ingrese una historia clinica: ');
  readln(hc);
  writeln('Consultas de la HC ', hc, ': ', ConsultasDeHC(a, hc));   { d }

  write('Ingrese un costo: ');
  readln(valor);
  writeln('Consultas con costo mayor a ', valor:0:2, ': ',
          ConsultasCaras(a, valor));                          { e }

  write('Ingrese la primera HC: ');
  readln(h1);
  write('Ingrese la segunda HC: ');
  readln(h2);
  if (h1 > h2) then
  begin
    aux:= h1;
    h1:= h2;
    h2:= aux;
  end;
  writeln('Costo total entre HC ', h1, ' y ', h2, ': $',
          CostoEnRango(a, h1, h2):0:2);                       { f }

  GenerarCostos(a, L);                                        { g }
  writeln('Costo total por HC:');
  InformarCostos(L);
end.