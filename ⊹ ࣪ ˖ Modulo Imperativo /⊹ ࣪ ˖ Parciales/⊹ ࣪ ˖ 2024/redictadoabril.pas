program ApellidoNombre;

{ P21 - Supermercado por sucursal
  Redictado - abril de 2024

  Un supermercado quiere llevar un registro de todas sus ventas. De cada venta se lee el
  código, dni del cliente, sucursal en la que compró (1..5) y monto gastado. La lectura se
  detiene con el código de venta 0. Se pide:
  A)  Crear una estructura eficiente para la búsqueda por dni de cliente; de cada cliente
  se guarda el monto gastado en cada sucursal.
  B)  Un módulo que reciba la estructura generada en A y un número de sucursal y
  retorne la cantidad de clientes que no gastaron nada en la sucursal.
  C)  Un módulo que reciba la estructura generada en A y un dni y retorne el monto
  total general gastado por dicho dni (es decir, la suma de los montos de todas las
  sucursales). }

{ DECISIONES:
  A) "Eficiente para la busqueda por dni" -> ABB por dni con UN nodo por
     cliente. "El monto gastado en cada sucursal" (1..5) -> dentro de cada nodo
     un vector acumulador [1..5] de reales. Al CREAR el nodo se ponen las 5
     sucursales en 0; despues, cada venta suma su monto en su sucursal.
     No se guardan las ventas sueltas (no las pide).
     El corte es codigo de venta = 0: se lee primero.
  B) La sucursal NO es la clave -> recorrido COMPLETO del arbol. Para cada
     cliente se mira directo la posicion de la sucursal: si es 0, no gasto nada.
  C) El dni ES la clave -> se busca por un solo camino y se suman las 5
     posiciones de su vector. Si el dni no existe, el total es 0. }

const
  DIMF = 5;

type
  rangoSuc = 1..DIMF;

  venta = record
            codigo: integer;
            dni: integer;
            sucursal: rangoSuc;
            monto: real;
          end;

  vectorSuc = array [rangoSuc] of real;

  infoCliente = record
                  dni: integer;
                  gastos: vectorSuc;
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

{ Genera una venta al azar. Primero el codigo, que es el corte. }
procedure leerVenta (var v: venta);
begin
  v.codigo:= random(500);                      { 0..499: puede salir el 0 }
  if (v.codigo <> 0) then
  begin
    v.dni:= random(100) + 1;                   { rango chico para que se repitan }
    v.sucursal:= random(5) + 1;
    v.monto:= random(100000) / 100 + 100;
  end;
end;

{ Arbol por dni: si el cliente existe, suma el monto en su sucursal;
  si no existe, crea el nodo con las 5 sucursales en 0 y suma el monto }
procedure InsertarArbol (var a: arbol; v: venta);
var
  s: rangoSuc;
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= v.dni;
    for s:= 1 to DIMF do
      a^.dato.gastos[s]:= 0;                   { inicializar al CREAR el nodo }
    a^.dato.gastos[v.sucursal]:= v.monto;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (v.dni = a^.dato.dni) then
    a^.dato.gastos[v.sucursal]:= a^.dato.gastos[v.sucursal] + v.monto
  else if (v.dni < a^.dato.dni) then
    InsertarArbol(a^.HI, v)
  else
    InsertarArbol(a^.HD, v);
end;

{ Busca un dni bajando por un solo camino. Devuelve nil si no existe. }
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

{ Suma las 5 posiciones de un vector de gastos }
function SumarVector (g: vectorSuc): real;
var
  s: rangoSuc;
  total: real;
begin
  total:= 0;
  for s:= 1 to DIMF do
    total:= total + g[s];
  SumarVector:= total;
end;

{ Recorrido COMPLETO: cuenta los clientes con gasto 0 en la sucursal }
function ContarSinGasto (a: arbol; suc: integer): integer;
begin
  if (a = nil) then
    ContarSinGasto:= 0
  else if (a^.dato.gastos[suc] = 0) then
    ContarSinGasto:= 1 + ContarSinGasto(a^.HI, suc) + ContarSinGasto(a^.HD, suc)
  else
    ContarSinGasto:= ContarSinGasto(a^.HI, suc) + ContarSinGasto(a^.HD, suc);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso A }
procedure CargarVentas (var a: arbol);
var
  v: venta;
begin
  a:= nil;
  leerVenta(v);
  while (v.codigo <> 0) do
  begin
    InsertarArbol(a, v);
    leerVenta(v);
  end;
end;

{ Inciso B }
function ClientesSinGasto (a: arbol; suc: rangoSuc): integer;
begin
  ClientesSinGasto:= ContarSinGasto(a, suc);
end;

{ Inciso C }
function TotalCliente (a: arbol; dni: integer): real;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, dni);
  if (nodo = nil) then
    TotalCliente:= 0
  else
    TotalCliente:= SumarVector(nodo^.dato.gastos);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  suc, dni: integer;
begin
  randomize;

  CargarVentas(a);                                            { A }

  write('Ingrese una sucursal (1..5): ');
  readln(suc);
  writeln('Clientes que no gastaron nada en la sucursal ', suc, ': ',
          ClientesSinGasto(a, suc));                          { B }

  write('Ingrese un dni: ');
  readln(dni);
  writeln('Monto total gastado por el dni ', dni, ': $',
          TotalCliente(a, dni):0:2);                          { C }
end.