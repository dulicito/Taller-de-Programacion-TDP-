program ApellidoNombre;

{ P20 - Polizas de una compania de seguros
  Redictado - Tema 2 - 08/04/2024

  Se desea procesar las pólizas de una compañía de seguros. De cada poliza se conoce:
  DNI del cliente, suma asegurada, valor cuota y fecha de vencimiento. Un cliente puede
  tener más de una póliza. Las pólizas se comenzaron a emitir a partir del 2000 y
  finalizaron de emitirse en 2023. Realice un programa que contenga:
  a)  Un módulo que lea pólizas, hasta leer una póliza con DNI -1, y las almacene en una
  estructura eficiente para la búsqueda por suma asegurada.
  b)  Un módulo que reciba la estructura generada en a) y devuelva otra estructura con
  las pólizas cuya suma asegurada sea menor a un valor recibido por parámetro.
  Esta estructura debe estar agrupada por año de vencimiento y ordenada por DNI
  de cliente.
  c)  Un módulo que reciba la estructura generada en b) y devuelva la cantidad de
  pólizas de un cliente cuyo DNI se recibe por parámetro. }

{ DECISIONES:
  a) "Eficiente para la busqueda por suma asegurada" -> ABB por suma asegurada
     (real), con UNA poliza por nodo; las sumas repetidas van a la derecha.
     El corte es DNI = -1: se lee primero.
  b) La suma asegurada ES la clave y se pide "menor a" un valor (un solo
     extremo, sin incluirlo) -> poda de un lado: si la suma del nodo es >= al
     valor, el nodo y todo su lado derecho no sirven -> solo se baja por HI.
     "Agrupada por anio de vencimiento" -> vector [2000..2023] de listas
     (las polizas se emitieron entre 2000 y 2023: se toma ese rango como anio
     de vencimiento). "Ordenada por DNI" -> cada lista con insertar ordenado
     por DNI (ascendente). Las 24 listas en nil antes de recorrer.
  c) Recibe la estructura de b). El DNI no es el indice del vector, asi que
     hay que mirar los 24 anios. Pero cada lista esta ORDENADA por DNI: se
     avanza mientras el DNI sea menor, se cuentan los iguales y se corta
     (corte temprano, no se recorre la lista entera). }

type
  rangoAnio = 2000..2023;

  fecha = record
            dia: integer;
            mes: integer;
            anio: rangoAnio;
          end;

  poliza = record
             dni: integer;
             suma: real;
             cuota: real;
             vencimiento: fecha;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: poliza;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: poliza;
                sig: lista;
              end;

  vectorAnios = array [rangoAnio] of lista;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una poliza al azar. Primero el DNI, que es el corte. }
procedure leerPoliza (var p: poliza);
begin
  p.dni:= random(300) - 1;                     { -1..298: puede salir el -1 }
  if (p.dni <> -1) then
  begin
    p.suma:= random(1000) * 1000 + 50000;
    p.cuota:= random(100000) / 100 + 500;
    p.vencimiento.dia:= random(28) + 1;
    p.vencimiento.mes:= random(12) + 1;
    p.vencimiento.anio:= random(24) + 2000;    { 2000..2023 }
  end;
end;

{ ABB por suma asegurada, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; p: poliza);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= p;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (p.suma < a^.dato.suma) then
    InsertarArbol(a^.HI, p)
  else
    InsertarArbol(a^.HD, p);
end;

{ Inserta la poliza en la lista manteniendo el orden ascendente por DNI }
procedure InsertarOrdenado (var L: lista; p: poliza);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= p;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.dni < p.dni) do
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

procedure InicializarVector (var v: vectorAnios);
var
  an: rangoAnio;
begin
  for an:= 2000 to 2023 do
    v[an]:= nil;
end;

{ Polizas con suma < valor, con poda de un solo lado }
procedure FiltrarMenores (a: arbol; valor: real; var v: vectorAnios);
begin
  if (a <> nil) then
  begin
    if (a^.dato.suma >= valor) then
      FiltrarMenores(a^.HI, valor, v)                 { no cumple: solo izquierda }
    else
    begin
      FiltrarMenores(a^.HI, valor, v);
      InsertarOrdenado(v[a^.dato.vencimiento.anio], a^.dato);
      FiltrarMenores(a^.HD, valor, v);
    end;
  end;
end;

{ Cuenta las polizas de un DNI en una lista ORDENADA por DNI (corte temprano) }
function ContarDni (L: lista; dni: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) and (L^.dato.dni < dni) do      { salteo los menores }
    L:= L^.sig;
  while (L <> nil) and (L^.dato.dni = dni) do      { cuento los iguales }
  begin
    cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarDni:= cant;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarPolizas (var a: arbol);
var
  p: poliza;
begin
  a:= nil;
  leerPoliza(p);
  while (p.dni <> -1) do
  begin
    InsertarArbol(a, p);
    leerPoliza(p);
  end;
end;

{ Inciso b }
procedure PolizasMenores (a: arbol; valor: real; var v: vectorAnios);
begin
  InicializarVector(v);
  FiltrarMenores(a, valor, v);
end;

{ Inciso c }
function CantidadPolizasCliente (v: vectorAnios; dni: integer): integer;
var
  an: rangoAnio;
  cant: integer;
begin
  cant:= 0;
  for an:= 2000 to 2023 do
    cant:= cant + ContarDni(v[an], dni);
  CantidadPolizasCliente:= cant;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorAnios;
  valor: real;
  dni: integer;
begin
  randomize;

  CargarPolizas(a);                                           { a }

  write('Ingrese una suma asegurada: ');
  readln(valor);
  PolizasMenores(a, valor, v);                                { b }

  write('Ingrese un DNI: ');
  readln(dni);
  writeln('Polizas del DNI ', dni, ' con suma menor a ', valor:0:2, ': ',
          CantidadPolizasCliente(v, dni));                    { c }
end.