program ApellidoNombre;

{ P02 - Comercio - compras julio 2022
  Turno B - Tema 1 - 2023 (fecha no visible)

  Un comercio necesita el procesamiento de las compras realizadas por sus clientes
  durante el mes de julio de 2022. De cada compra se conoce código del cliente, día,
  cantidad de productos y monto pagado.
  a)  Implementar un módulo que lea compras, genere y retorne una estructura
  adecuada para la búsqueda por código del cliente, donde para cada código de
  cliente se almacenan juntas todas sus compras (día, cantidad de productos y
  monto) que realizó. La lectura finaliza con cantidad de productos 0. Se sugiere
  utilizar el módulo leerRegistro().
  b)  Implementar un módulo que reciba la estructura generada en a) y un código de
  cliente y retorne todas las compras de dicho cliente.
  c)  Realizar un módulo recursivo que reciba la estructura que retorna el inciso b) y
  retorne el monto de la compra con mayor cantidad de productos. }

{ DECISIONES:
  a) "Adecuada para la busqueda por codigo del cliente" -> ABB por cliente.
     "Para cada cliente, juntas todas sus compras" -> arbol de listas: UN nodo
     por cliente y la lista de sus compras. En la lista va lo que pide: dia,
     cantidad de productos y monto (sin el cliente, que ya esta en el nodo).
     El corte es cantidad de productos = 0: se lee primero.
  b) El cliente ES la clave -> se busca por un solo camino. "Retorne todas las
     compras" -> se devuelve la LISTA de ese nodo (si no existe, nil).
  c) RECURSIVO sobre la LISTA de b). Se busca el maximo por CANTIDAD de
     productos y se guarda el MONTO de esa compra -> parametros var
     (cantidad maxima y su monto). Una funcion del inciso devuelve el monto. }

type
  { Lo que se lee }
  registro = record
               cliente: integer;
               dia: integer;
               cant: integer;
               monto: real;
             end;

  { Lo que se guarda en la lista }
  compra = record
             dia: integer;
             cant: integer;
             monto: real;
           end;

  lista = ^nodoLista;
  nodoLista = record
                dato: compra;
                sig: lista;
              end;

  infoCliente = record
                  cliente: integer;
                  compras: lista;
                end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCliente;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una compra al azar. Primero la cantidad, que es el corte. }
procedure leerRegistro (var r: registro);
begin
  r.cant:= random(15);                         { 0..14: puede salir el 0 }
  if (r.cant <> 0) then
  begin
    r.cliente:= random(50) + 1;                { rango chico para que se repitan }
    r.dia:= random(31) + 1;
    r.monto:= random(100000) / 100 + 100;
  end;
end;

procedure AgregarAdelante (var L: lista; c: compra);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= c;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por cliente: si existe, agrega la compra a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega la compra }
procedure InsertarArbol (var a: arbol; cli: integer; c: compra);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.cliente:= cli;
    a^.dato.compras:= nil;
    AgregarAdelante(a^.dato.compras, c);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (cli = a^.dato.cliente) then
    AgregarAdelante(a^.dato.compras, c)
  else if (cli < a^.dato.cliente) then
    InsertarArbol(a^.HI, cli, c)
  else
    InsertarArbol(a^.HD, cli, c);
end;

{ Busca un cliente bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; cli: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (cli = a^.dato.cliente) then
    Buscar:= a
  else if (cli < a^.dato.cliente) then
    Buscar:= Buscar(a^.HI, cli)
  else
    Buscar:= Buscar(a^.HD, cli);
end;

{ RECURSIVO sobre la lista: maximo por cantidad de productos,
  guardando el monto de esa compra }
procedure MaximoRecursivo (L: lista; var maxCant: integer; var montoMax: real);
begin
  if (L <> nil) then
  begin
    if (L^.dato.cant > maxCant) then
    begin
      maxCant:= L^.dato.cant;
      montoMax:= L^.dato.monto;
    end;
    MaximoRecursivo(L^.sig, maxCant, montoMax);
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguna');
  while (L <> nil) do
  begin
    writeln('  Dia ', L^.dato.dia, ' - ', L^.dato.cant, ' productos - $',
            L^.dato.monto:0:2);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarCompras (var a: arbol);
var
  r: registro;
  c: compra;
begin
  a:= nil;
  leerRegistro(r);
  while (r.cant <> 0) do
  begin
    c.dia:= r.dia;
    c.cant:= r.cant;
    c.monto:= r.monto;
    InsertarArbol(a, r.cliente, c);
    leerRegistro(r);
  end;
end;

{ Inciso b }
function ComprasDeCliente (a: arbol; cli: integer): lista;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, cli);
  if (nodo = nil) then
    ComprasDeCliente:= nil
  else
    ComprasDeCliente:= nodo^.dato.compras;
end;

{ Inciso c }
function MontoMayorCantidad (L: lista): real;
var
  maxCant: integer;
  montoMax: real;
begin
  maxCant:= -1;
  montoMax:= 0;
  MaximoRecursivo(L, maxCant, montoMax);
  MontoMayorCantidad:= montoMax;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  cli: integer;
begin
  randomize;

  CargarCompras(a);                                           { a }

  write('Ingrese un codigo de cliente: ');
  readln(cli);
  L:= ComprasDeCliente(a, cli);                               { b }
  writeln('Compras del cliente ', cli, ':');
  InformarLista(L);

  if (L = nil) then                                           { c }
    writeln('El cliente no tiene compras')
  else
    writeln('Monto de la compra con mas productos: $',
            MontoMayorCantidad(L):0:2);
end.