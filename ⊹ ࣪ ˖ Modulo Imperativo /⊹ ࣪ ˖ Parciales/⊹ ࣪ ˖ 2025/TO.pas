program ApellidoNombre;

{ P49 - MrStore
  Turno O - 16/09/2025

  MrStore requiere procesar las compras realizadas por sus clientes durante el año 2024.
  a)  Implementar un módulo que lea compras de productos. De cada compra se lee
  código del producto, código de cliente, día y mes. La lectura finaliza con el código
  de cliente 0. Se sugiere utilizar el módulo leerCompra(). El módulo debe retornar
  un vector donde se almacenen las compras agrupadas por mes. Las compras de
  cada mes deben quedar almacenadas en un árbol binario de búsqueda ordenado
  por código de producto.
  b)  Implementar un módulo recursivo que reciba el vector generado en a) y retorne el
  mes con mayor cantidad de compras.
  c)  Implementar un módulo que reciba el vector generado en a), un número de mes y
  un código de producto, y retorne si fue comprado o no el producto ingresado en el
  mes recibido. }

{ DECISIONES:
  a) "Agrupadas por mes" (1..12) -> vector [1..12] de arboles. Cada arbol es un
     ABB por codigo de producto con UNA compra por nodo; si un producto se
     repite va a la derecha. Las 12 posiciones en nil ANTES de leer.
     El corte es codigo de cliente = 0: se lee primero.
  b) RECURSIVO sobre el vector (por posicion 1..12). La cantidad de compras de
     un mes = cantidad de nodos de su arbol (recorrido completo con una funcion
     que cuenta). El maximo se lleva en dos parametros var (cantidad y mes) y
     una funcion del inciso devuelve solo el mes.
  c) El mes elige la posicion del vector (acceso directo) y el producto ES la
     clave del arbol -> se busca por un solo camino. Devuelve boolean. }

type
  rangoMes = 1..12;

  compra = record
             producto: integer;
             cliente: integer;
             dia: integer;
             mes: rangoMes;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: compra;
                HI: arbol;
                HD: arbol;
              end;

  vectorMeses = array [rangoMes] of arbol;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una compra al azar. Primero el cliente, que es el corte. }
procedure leerCompra (var c: compra);
begin
  c.cliente:= random(300);                     { 0..299: puede salir el 0 }
  if (c.cliente <> 0) then
  begin
    c.producto:= random(100) + 1;              { rango chico para que se repitan }
    c.dia:= random(31) + 1;
    c.mes:= random(12) + 1;
  end;
end;

procedure InicializarVector (var v: vectorMeses);
var
  m: rangoMes;
begin
  for m:= 1 to 12 do
    v[m]:= nil;
end;

{ ABB por codigo de producto, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; c: compra);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= c;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (c.producto < a^.dato.producto) then
    InsertarArbol(a^.HI, c)
  else
    InsertarArbol(a^.HD, c);
end;

{ Cantidad de nodos del arbol (recorrido completo) }
function Contar (a: arbol): integer;
begin
  if (a = nil) then
    Contar:= 0
  else
    Contar:= 1 + Contar(a^.HI) + Contar(a^.HD);
end;

{ RECURSIVO sobre el vector: desde la posicion pos hasta 12,
  actualiza el maximo (cantidad y mes) }
procedure MaximoRecursivo (v: vectorMeses; pos: integer; var maxCant, maxMes: integer);
var
  cant: integer;
begin
  if (pos <= 12) then
  begin
    cant:= Contar(v[pos]);
    if (cant > maxCant) then
    begin
      maxCant:= cant;
      maxMes:= pos;
    end;
    MaximoRecursivo(v, pos + 1, maxCant, maxMes);
  end;
end;

{ Busca un producto bajando por un solo camino }
function Buscar (a: arbol; prod: integer): boolean;
begin
  if (a = nil) then
    Buscar:= false
  else if (prod = a^.dato.producto) then
    Buscar:= true
  else if (prod < a^.dato.producto) then
    Buscar:= Buscar(a^.HI, prod)
  else
    Buscar:= Buscar(a^.HD, prod);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarCompras (var v: vectorMeses);
var
  c: compra;
begin
  InicializarVector(v);
  leerCompra(c);
  while (c.cliente <> 0) do
  begin
    InsertarArbol(v[c.mes], c);
    leerCompra(c);
  end;
end;

{ Inciso b }
function MesMasCompras (v: vectorMeses): integer;
var
  maxCant, maxMes: integer;
begin
  maxCant:= -1;
  maxMes:= 0;
  MaximoRecursivo(v, 1, maxCant, maxMes);
  MesMasCompras:= maxMes;
end;

{ Inciso c }
function FueComprado (v: vectorMeses; mes: rangoMes; prod: integer): boolean;
begin
  FueComprado:= Buscar(v[mes], prod);
end;


{ ==================== Programa principal ==================== }
var
  v: vectorMeses;
  mes, prod: integer;
begin
  randomize;

  CargarCompras(v);                                           { a }

  writeln('Mes con mas compras: ', MesMasCompras(v));         { b }

  write('Ingrese un mes (1..12): ');
  readln(mes);
  write('Ingrese un codigo de producto: ');
  readln(prod);
  if FueComprado(v, mes, prod) then                           { c }
    writeln('El producto ', prod, ' se compro en el mes ', mes)
  else
    writeln('El producto ', prod, ' NO se compro en el mes ', mes);
end.