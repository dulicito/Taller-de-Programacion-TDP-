program ApellidoNombre;

{ Final - Mesa febrero (2da) - 24/02/2026 - Supermercado (compras por DNI)

  Un supermercado desea un sistema que le permita organizar la información de las compras de
  sus clientes. El supermercado tiene registrada en papel todas las compras de sus clientes, de las
  cuales se conoce el DNI del cliente, cantidad de productos comprados y monto de la compra. Un
  mismo cliente pudo haber hecho más de una compra.
  Implemente un programa en pascal que contenga e invoque a:
  a) Un módulo que lea información de las compras (hasta ingresar una con DNI igual a cero) y
  genere una estructura que permita la búsqueda eficiente por DNI y que, para un mismo DNI de
  cliente, contabilice el total de compras realizadas y el monto total abonado en concepto de
  compras.
  b) Un módulo que reciba la estructura generada en a) y un número X, y devuelva una lista
  ordenada por DNI que contenga todos los clientes que hayan efectuado un número de compras
  mayor a X.
  c) Un módulo que reciba la estructura generada en a) y el DNI de un cliente, y retorne toda la
  información contabilizada para dicho cliente. }

{ DECISIONES:
  El monto es real.
  a) "Busqueda eficiente por DNI" -> ABB por DNI con UN nodo por cliente.
     "Para un mismo DNI contabilice el total de compras y el monto total" ->
     el nodo guarda DNI, contador y acumulador (la cantidad de productos no
     se guarda: no se pide contabilizarla). Si el cliente existe se suma 1 y
     el monto; si no, se crea con 1 y el monto.
     El corte es DNI = 0: se lee primero y si es 0 no se lee el resto.
  b) La cantidad de compras NO es la clave -> hay que visitar TODOS los nodos.
     "Mayor a X" -> estricto (cant > X). La lista se ordena por DNI, que SI es
     la clave -> recorrido HD - nodo - HI con agregar adelante: la lista queda
     de MENOR a MAYOR DNI (sin insertar ordenado).
  c) El DNI ES la clave -> busqueda por UN SOLO camino. El enunciado no lo
     aclara, pero el DNI podria no estar cargado -> se devuelve un boolean
     (existe) junto con la informacion. }

type
  compra = record
             dni: integer;
             productos: integer;
             monto: real;
           end;

  infoCliente = record
                  dni: integer;
                  cantCompras: integer;
                  montoTotal: real;
                end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCliente;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: infoCliente;
                sig: lista;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una compra al azar. Primero el DNI, que es el corte:
  random(50) puede dar 0; el rango es chico para que se repitan clientes. }
procedure leerCompra (var c: compra);
begin
  c.dni:= random(50);
  if (c.dni <> 0) then
  begin
    c.productos:= random(30) + 1;
    c.monto:= random(100000) / 100 + 500;      { 500 .. 1499.99 }
  end;
end;

{ ABB por DNI: si existe suma 1 y el monto; si no, lo crea con esta compra }
procedure InsertarArbol (var a: arbol; c: compra);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= c.dni;
    a^.dato.cantCompras:= 1;
    a^.dato.montoTotal:= c.monto;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (c.dni = a^.dato.dni) then
  begin
    a^.dato.cantCompras:= a^.dato.cantCompras + 1;
    a^.dato.montoTotal:= a^.dato.montoTotal + c.monto;
  end
  else if (c.dni < a^.dato.dni) then
    InsertarArbol(a^.HI, c)
  else
    InsertarArbol(a^.HD, c);
end;

procedure AgregarAdelante (var L: lista; ic: infoCliente);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= ic;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Recorrido COMPLETO (la cantidad no es la clave), en orden HD - nodo - HI
  con agregar adelante: la lista queda de menor a mayor DNI. }
procedure RecorrerMasDeX (a: arbol; x: integer; var L: lista);
begin
  if (a <> nil) then
  begin
    RecorrerMasDeX(a^.HD, x, L);
    if (a^.dato.cantCompras > x) then
      AgregarAdelante(L, a^.dato);
    RecorrerMasDeX(a^.HI, x, L);
  end;
end;

{ Busca un DNI bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; d: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (d = a^.dato.dni) then
    Buscar:= a
  else if (d < a^.dato.dni) then
    Buscar:= Buscar(a^.HI, d)
  else
    Buscar:= Buscar(a^.HD, d);
end;

procedure InformarCliente (ic: infoCliente);
begin
  writeln('  DNI ', ic.dni, ': ', ic.cantCompras, ' compras - $', ic.montoTotal:0:2);
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    InformarCliente(L^.dato);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarCompras (var a: arbol);
var
  c: compra;
begin
  a:= nil;
  leerCompra(c);
  while (c.dni <> 0) do
  begin
    InsertarArbol(a, c);
    leerCompra(c);
  end;
end;

{ Inciso b }
procedure ClientesMasDeX (a: arbol; x: integer; var L: lista);
begin
  L:= nil;
  RecorrerMasDeX(a, x, L);
end;

{ Inciso c: devuelve la informacion del cliente d y si existe }
procedure InfoDeCliente (a: arbol; d: integer; var ic: infoCliente; var existe: boolean);
var
  nodo: arbol;
begin
  nodo:= Buscar(a, d);
  if (nodo = nil) then
    existe:= false
  else
  begin
    ic:= nodo^.dato;
    existe:= true;
  end;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  x, d: integer;
  ic: infoCliente;
  existe: boolean;
begin
  randomize;

  CargarCompras(a);                                           { a }

  write('Ingrese un numero X: ');
  readln(x);
  ClientesMasDeX(a, x, L);                                    { b }
  writeln('Clientes con mas de ', x, ' compras (por DNI):');
  InformarLista(L);

  write('Ingrese un DNI: ');
  readln(d);
  InfoDeCliente(a, d, ic, existe);                            { c }
  if existe then
    InformarCliente(ic)
  else
    writeln('El cliente con DNI ', d, ' no tiene compras registradas');
end.