program ApellidoNombre;

{ P46 - Supermercado Consumo
  Turno L - 16/09/2025

  El supermercado Consumo necesita un sistema para procesar la información de sus
  ventas. De cada venta se conoce: DNI de cliente, código de sucursal (1 a 10), número
  de factura y monto.
  a)  Implementar un módulo que lea información de las ventas (la lectura finaliza al
  ingresar código de cliente 0) y retorne:
  i)  Una estructura de datos eficiente para la búsqueda por DNI de cliente. Para
  cada DNI debe almacenarse una lista de todas sus compras (número de
  factura y monto).
  ii)  Una estructura de datos que almacene la cantidad de ventas de cada sucursal.
  b)  Realizar un módulo que reciba la estructura generada en el inciso a) i, un monto y
  un DNI. El módulo debe retornar la cantidad de facturas cuyo monto es inferior al
  monto ingresado para el DNI ingresado.
  c)  Realizar un módulo recursivo que reciba la estructura generada en inciso a)ii y un
  valor entero y retorne si existe o no una sucursal con cantidad de ventas igual al
  valor recibido. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  "Eficiente para la busqueda por DNI" -> ABB por DNI, con UN nodo por
         cliente y la lista de sus compras (arbol de listas). En la lista se
         guarda solo lo que pide: numero de factura y monto.
     ii. "Cantidad de ventas de cada sucursal" (1..10) -> vector contador
         [1..10] en 0 antes de leer; por cada venta se suma 1 en su sucursal.
     El corte es el cliente (DNI) = 0: se lee primero.
  b) El DNI ES la clave -> se busca por un solo camino. El monto NO es la
     clave: se recorre la lista entera de ese cliente contando las facturas
     con monto < al ingresado ("inferior" = estrictamente menor).
     Si el DNI no existe, la cantidad es 0.
  c) "Si existe o no" -> funcion recursiva booleana sobre el vector.
     Caso base: me pase de la ultima posicion -> false. Si la posicion actual
     tiene el valor -> true y corta. Si no -> sigue con la siguiente. }

type
  rangoSuc = 1..10;

  { Lo que se lee }
  venta = record
            dni: integer;
            sucursal: rangoSuc;
            factura: integer;
            monto: real;
          end;

  { Lo que se guarda en la lista }
  compra = record
             factura: integer;
             monto: real;
           end;

  lista = ^nodoLista;
  nodoLista = record
                dato: compra;
                sig: lista;
              end;

  infoCliente = record
                  dni: integer;
                  compras: lista;
                end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCliente;
                HI: arbol;
                HD: arbol;
              end;

  vectorSuc = array [rangoSuc] of integer;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una venta al azar. Primero el DNI, que es el corte. }
procedure leerVenta (var v: venta);
begin
  v.dni:= random(300);                         { 0..299: puede salir el 0 }
  if (v.dni <> 0) then
  begin
    v.sucursal:= random(10) + 1;
    v.factura:= random(10000) + 1;
    v.monto:= random(100000) / 100 + 100;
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

{ Arbol de listas por DNI: si el cliente existe, agrega la compra a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega la compra }
procedure InsertarArbol (var a: arbol; dni: integer; c: compra);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= dni;
    a^.dato.compras:= nil;
    AgregarAdelante(a^.dato.compras, c);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (dni = a^.dato.dni) then
    AgregarAdelante(a^.dato.compras, c)
  else if (dni < a^.dato.dni) then
    InsertarArbol(a^.HI, dni, c)
  else
    InsertarArbol(a^.HD, dni, c);
end;

procedure InicializarVector (var v: vectorSuc);
var
  s: rangoSuc;
begin
  for s:= 1 to 10 do
    v[s]:= 0;
end;

{ Busca un DNI bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; dni: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (dni = a^.dato.dni) then
    Buscar:= a
  else if (dni < a^.dato.dni) then
    Buscar:= Buscar(a^.HI, dni)
  else
    Buscar:= Buscar(a^.HD, dni);
end;

{ Cuenta las compras con monto < m recorriendo TODA la lista }
function ContarMenores (L: lista; m: real): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.monto < m) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarMenores:= cant;
end;

{ RECURSIVO: true si alguna posicion desde pos hasta 10 tiene el valor }
function ExisteRecursivo (v: vectorSuc; pos, valor: integer): boolean;
begin
  if (pos > 10) then
    ExisteRecursivo:= false                    { caso base: recorri todo y no estaba }
  else if (v[pos] = valor) then
    ExisteRecursivo:= true                     { lo encontre: corta }
  else
    ExisteRecursivo:= ExisteRecursivo(v, pos + 1, valor);
end;

procedure InformarVector (v: vectorSuc);
var
  s: rangoSuc;
begin
  for s:= 1 to 10 do
    writeln('  Sucursal ', s, ': ', v[s], ' ventas');
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarVentas (var a: arbol; var vs: vectorSuc);
var
  ven: venta;
  c: compra;
begin
  a:= nil;
  InicializarVector(vs);
  leerVenta(ven);
  while (ven.dni <> 0) do
  begin
    c.factura:= ven.factura;
    c.monto:= ven.monto;
    InsertarArbol(a, ven.dni, c);                          { i }
    vs[ven.sucursal]:= vs[ven.sucursal] + 1;               { ii }
    leerVenta(ven);
  end;
end;

{ Inciso b }
function FacturasMenores (a: arbol; m: real; dni: integer): integer;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, dni);
  if (nodo = nil) then
    FacturasMenores:= 0
  else
    FacturasMenores:= ContarMenores(nodo^.dato.compras, m);
end;

{ Inciso c }
function ExisteSucursal (vs: vectorSuc; valor: integer): boolean;
begin
  ExisteSucursal:= ExisteRecursivo(vs, 1, valor);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  vs: vectorSuc;
  m: real;
  dni, valor: integer;
begin
  randomize;

  CargarVentas(a, vs);                                        { a }
  writeln('Ventas por sucursal:');
  InformarVector(vs);

  write('Ingrese un monto: ');
  readln(m);
  write('Ingrese un DNI: ');
  readln(dni);
  writeln('Facturas del DNI ', dni, ' con monto inferior a ', m:0:2, ': ',
          FacturasMenores(a, m, dni));                        { b }

  write('Ingrese una cantidad de ventas: ');
  readln(valor);
  if ExisteSucursal(vs, valor) then                           { c }
    writeln('Existe una sucursal con ', valor, ' ventas')
  else
    writeln('No existe ninguna sucursal con ', valor, ' ventas');
end.