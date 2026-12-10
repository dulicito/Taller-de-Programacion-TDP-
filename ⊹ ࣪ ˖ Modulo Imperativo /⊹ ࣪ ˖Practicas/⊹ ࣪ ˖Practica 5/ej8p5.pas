program ApellidoNombre;

{ Adicionales - Ejercicio 8 - Supermercado (mismo esquema que el parcial P40)

  8) Un supermercado necesita implementar un programa para procesar la información de sus
  ventas. De cada venta se conoce: DNI de cliente, código de sucursal (1..10), número de
  factura y monto total de la venta. En el programa se debe:
  a) Implementar un módulo que lea información de las ventas. La lectura finaliza al
  ingresar DNI de cliente igual a 0 y se debe retornar dos estructuras de datos:
  i) Una estructura de datos eficiente para la búsqueda por DNI de cliente. Para cada
  DNI debe almacenarse una lista de todas sus compras (número de factura y monto
  total).
  ii) Una estructura de datos que almacene la cantidad de ventas para cada sucursal.
  b) Implementar un módulo que reciba la estructura generada en el inciso a) i), un monto y
  un DNI. El módulo debe retornar la cantidad de facturas cuyo monto es superior al
  monto recibido para el DNI recibido.
  c) Implementar un módulo recursivo que reciba la estructura generada en inciso a) ii) y
  retorne el código de sucursal con mayor cantidad de ventas. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  "Eficiente para la busqueda por DNI" -> ABB por DNI, con UN nodo por
         cliente y la lista de sus compras (arbol de listas). En la lista se
         guarda solo lo que pide: numero de factura y monto.
     ii. "Cantidad de ventas de cada sucursal" (1..10) -> vector contador
         [1..10] en 0 antes de leer; por cada venta se suma 1 en su sucursal.
     El corte es DNI = 0: se lee primero.
  b) El DNI ES la clave -> se busca por un solo camino. El monto NO es la
     clave: se recorre la lista entera de ese cliente contando las facturas
     con monto > al ingresado ("superior" = estrictamente mayor).
     Si el DNI no existe, la cantidad es 0.
  c) RECURSIVO sobre el vector (por posicion 1..10). El maximo se lleva en dos
     parametros var (cantidad y sucursal) y una funcion del inciso devuelve
     solo el codigo de sucursal. }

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

{ Cuenta las compras con monto > m recorriendo TODA la lista }
function ContarMayores (L: lista; m: real): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.monto > m) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarMayores:= cant;
end;

{ RECURSIVO sobre el vector: desde la posicion pos hasta 10,
  actualiza el maximo (cantidad y sucursal) }
procedure MaximoRecursivo (v: vectorSuc; pos: integer; var maxCant, maxSuc: integer);
begin
  if (pos <= 10) then
  begin
    if (v[pos] > maxCant) then
    begin
      maxCant:= v[pos];
      maxSuc:= pos;
    end;
    MaximoRecursivo(v, pos + 1, maxCant, maxSuc);
  end;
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
function FacturasMayores (a: arbol; m: real; dni: integer): integer;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, dni);
  if (nodo = nil) then
    FacturasMayores:= 0
  else
    FacturasMayores:= ContarMayores(nodo^.dato.compras, m);
end;

{ Inciso c }
function SucursalMasVentas (vs: vectorSuc): integer;
var
  maxCant, maxSuc: integer;
begin
  maxCant:= -1;
  maxSuc:= 0;
  MaximoRecursivo(vs, 1, maxCant, maxSuc);
  SucursalMasVentas:= maxSuc;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  vs: vectorSuc;
  m: real;
  dni: integer;
begin
  randomize;

  CargarVentas(a, vs);                                        { a }
  writeln('Ventas por sucursal:');
  InformarVector(vs);

  write('Ingrese un monto: ');
  readln(m);
  write('Ingrese un DNI: ');
  readln(dni);
  writeln('Facturas del DNI ', dni, ' con monto superior a ', m:0:2, ': ',
          FacturasMayores(a, m, dni));                        { b }

  writeln('Sucursal con mas ventas: ', SucursalMasVentas(vs)); { c }
end.