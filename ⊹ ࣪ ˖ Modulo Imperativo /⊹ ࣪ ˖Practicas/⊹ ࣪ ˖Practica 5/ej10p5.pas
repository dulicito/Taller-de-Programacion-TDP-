program ApellidoNombre;

{ Adicionales - Ejercicio 10 - Supermercado por mes (mismo esquema que P42/P32/P03)

  10) Un supermercado necesita implementar un programa para administrar las compras
  realizadas por sus clientes durante el año 2025. De cada compra se lee el código de
  cliente, día del mes (1..31), mes (1..12) y monto total gastado. La lectura finaliza cuando se
  lee el cliente con código 0. En el programa se debe:
  a) Implementar un módulo que lea la información de las compras y retorne un árbol
  binario de búsqueda ordenado por código de cliente. Para cada código de cliente, se
  debe almacenar un vector con el monto total gastado por dicho cliente en cada mes del
  año 2025.
  b) Realizar un módulo que reciba la estructura generada en el inciso a) y un código de
  cliente, y retorne el mes con mayor gasto de dicho cliente.
  c) Realizar un módulo que reciba la estructura generada en el inciso a) y un número de
  mes, y retorne la cantidad de clientes que no gastaron nada en dicho mes. }

{ DECISIONES:
  a) ABB por codigo de cliente con UN nodo por cliente. Dentro de cada nodo,
     un vector acumulador [1..12] de reales: en la posicion m esta el total
     gastado en ese mes. Al CREAR el nodo se ponen los 12 meses en 0; despues,
     cada compra suma su monto en la posicion de su mes. No se guardan las
     compras sueltas (no las pide). El corte es cliente = 0: se lee primero.
  b) El cliente ES la clave -> se busca por un solo camino. Despues, maximo
     comun sobre los 12 meses de su vector (devuelve el mes).
     Si el cliente no existe, devuelve 0.
  c) El mes NO es la clave -> recorrido COMPLETO del arbol. Para cada cliente
     se mira directo la posicion del mes en su vector: si es 0, no gasto nada. }

type
  rangoMes = 1..12;

  compra = record
             cliente: integer;
             dia: integer;
             mes: rangoMes;
             monto: real;
           end;

  vectorMeses = array [rangoMes] of real;

  infoCliente = record
                  cliente: integer;
                  gastos: vectorMeses;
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

{ Genera una compra al azar. Primero el cliente, que es el corte. }
procedure leerCompra (var c: compra);
begin
  c.cliente:= random(100);                     { 0..99: puede salir el 0 }
  if (c.cliente <> 0) then
  begin
    c.dia:= random(31) + 1;
    c.mes:= random(12) + 1;
    c.monto:= random(100000) / 100 + 100;
  end;
end;

{ Arbol por cliente: si el cliente existe, suma el monto en su mes;
  si no existe, crea el nodo con los 12 meses en 0 y suma el monto }
procedure InsertarArbol (var a: arbol; c: compra);
var
  m: rangoMes;
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.cliente:= c.cliente;
    for m:= 1 to 12 do
      a^.dato.gastos[m]:= 0;                   { inicializar al CREAR el nodo }
    a^.dato.gastos[c.mes]:= c.monto;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (c.cliente = a^.dato.cliente) then
    a^.dato.gastos[c.mes]:= a^.dato.gastos[c.mes] + c.monto
  else if (c.cliente < a^.dato.cliente) then
    InsertarArbol(a^.HI, c)
  else
    InsertarArbol(a^.HD, c);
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

{ Devuelve el mes con mayor gasto de un vector de 12 meses }
function MesMaximo (v: vectorMeses): integer;
var
  m: rangoMes;
  maxGasto: real;
  maxMes: integer;
begin
  maxGasto:= -1;
  maxMes:= 0;
  for m:= 1 to 12 do
    if (v[m] > maxGasto) then
    begin
      maxGasto:= v[m];
      maxMes:= m;
    end;
  MesMaximo:= maxMes;
end;

{ Recorrido COMPLETO: cuenta los clientes con gasto 0 en el mes }
function ContarSinGasto (a: arbol; mes: integer): integer;
begin
  if (a = nil) then
    ContarSinGasto:= 0
  else if (a^.dato.gastos[mes] = 0) then
    ContarSinGasto:= 1 + ContarSinGasto(a^.HI, mes) + ContarSinGasto(a^.HD, mes)
  else
    ContarSinGasto:= ContarSinGasto(a^.HI, mes) + ContarSinGasto(a^.HD, mes);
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
  while (c.cliente <> 0) do
  begin
    InsertarArbol(a, c);
    leerCompra(c);
  end;
end;

{ Inciso b }
function MesMayorGasto (a: arbol; cli: integer): integer;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, cli);
  if (nodo = nil) then
    MesMayorGasto:= 0
  else
    MesMayorGasto:= MesMaximo(nodo^.dato.gastos);
end;

{ Inciso c }
function ClientesSinGasto (a: arbol; mes: rangoMes): integer;
begin
  ClientesSinGasto:= ContarSinGasto(a, mes);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  cli, mes, res: integer;
begin
  randomize;

  CargarCompras(a);                                           { a }

  write('Ingrese un codigo de cliente: ');
  readln(cli);
  res:= MesMayorGasto(a, cli);                                { b }
  if (res = 0) then
    writeln('El cliente ', cli, ' no existe')
  else
    writeln('Mes con mayor gasto del cliente ', cli, ': ', res);

  write('Ingrese un mes (1..12): ');
  readln(mes);
  writeln('Clientes que no gastaron nada en el mes ', mes, ': ',
          ClientesSinGasto(a, mes));                          { c }
end.