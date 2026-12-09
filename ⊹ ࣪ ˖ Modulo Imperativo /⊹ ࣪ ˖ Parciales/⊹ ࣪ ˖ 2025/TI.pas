program ApellidoNombre;  

{ P43 - Repuestos de automotores
  Turno I - 17/09/2025

  Una casa de repuestos de automotores necesita un sistema para manejar el stock de
  repuestos.
  a)  Implementar un módulo que lea la información de los repuestos y retorne un árbol
  binario de búsqueda ordenado por código de marca, donde por cada código de
  marca agrupe los repuestos por código de modelo de automóvil (cada código de
  marca podrá tener a lo sumo 15 códigos de modelos de automóviles). De cada
  repuesto se lee: código de marca de automóvil, código de modelo (1..15), stock,
  año fabricación. La lectura finaliza al ingresar el código de marca 0.
  b)  Realice un módulo que reciba la estructura generada en a), un código de marca M
  y retorne una lista ordenada por código de modelo con aquellos repuestos
  pertenecientes al código de marca M cuyo stock es menor a 3.
  c)  Realice un módulo recursivo que reciba la estructura generada en b) y retorne la
  cantidad de repuestos cuyo stock es igual a 1. }

{ DECISIONES:
  a) ABB por codigo de marca, con UN nodo por marca. Dentro de cada nodo,
     "agrupar por modelo" (1..15) -> un vector [1..15] de listas: en la
     posicion m estan los repuestos de ese modelo. Al CREAR el nodo se
     ponen las 15 listas en nil.
  b) La marca ES la clave: se busca M por un solo camino. Despues se recorre
     el vector del modelo 1 al 15 y se agregan AL FINAL (AgregarAtras) los
     repuestos con stock < 3. Como se recorre en orden de modelo, la lista
     queda ordenada por modelo sin necesidad de InsertarOrdenado.
     Si la marca no existe, la lista queda vacia.
  c) Funcion recursiva sobre la lista: caso base lista vacia -> 0. }

type
  rangoModelo = 1..15;

  repuesto = record
               marca: integer;
               modelo: rangoModelo;
               stock: integer;
               anio: integer;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: repuesto;
                sig: lista;
              end;

  vectorModelos = array [rangoModelo] of lista;

  infoMarca = record
                marca: integer;
                modelos: vectorModelos;
              end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoMarca;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un repuesto al azar. Primero la marca, que es el corte. }
procedure LeerRepuesto (var r: repuesto);
begin
  r.marca:= random(50);                        { 0..49: puede salir el 0 }
  if (r.marca <> 0) then
  begin
    r.modelo:= random(15) + 1;                 { 1..15 }
    r.stock:= random(10);                      { 0..9 }
    r.anio:= random(25) + 2000;
  end;
end;

procedure AgregarAdelante (var L: lista; r: repuesto);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= r;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Agrega al final (mantiene el orden en que se agregan). ult apunta al ultimo. }
procedure AgregarAtras (var L, ult: lista; r: repuesto);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= r;
  nuevo^.sig:= nil;
  if (L = nil) then
    L:= nuevo
  else
    ult^.sig:= nuevo;
  ult:= nuevo;
end;

{ Arbol por marca: si la marca existe, agrega el repuesto en la lista de su
  modelo; si no existe, crea el nodo con las 15 listas vacias }
procedure InsertarArbol (var a: arbol; r: repuesto);
var
  m: rangoModelo;
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.marca:= r.marca;
    for m:= 1 to 15 do
      a^.dato.modelos[m]:= nil;                { inicializar al CREAR el nodo }
    AgregarAdelante(a^.dato.modelos[r.modelo], r);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (r.marca = a^.dato.marca) then
    AgregarAdelante(a^.dato.modelos[r.modelo], r)
  else if (r.marca < a^.dato.marca) then
    InsertarArbol(a^.HI, r)
  else
    InsertarArbol(a^.HD, r);
end;

{ Busca una marca bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; marca: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (marca = a^.dato.marca) then
    Buscar:= a
  else if (marca < a^.dato.marca) then
    Buscar:= Buscar(a^.HI, marca)
  else
    Buscar:= Buscar(a^.HD, marca);
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  No hay repuestos con stock menor a 3 para esa marca');
  while (L <> nil) do
  begin
    writeln('  Modelo: ', L^.dato.modelo, '  Stock: ', L^.dato.stock,
            '  Anio: ', L^.dato.anio);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarRepuestos (var a: arbol);
var
  r: repuesto;
begin
  a:= nil;
  LeerRepuesto(r);
  while (r.marca <> 0) do
  begin
    InsertarArbol(a, r);
    LeerRepuesto(r);
  end;
end;

{ Inciso b }
procedure StockBajo (a: arbol; marcaM: integer; var res: lista);
var
  nodo: arbol;
  ult, L: lista;
  m: rangoModelo;
begin
  res:= nil;
  nodo:= Buscar(a, marcaM);
  if (nodo <> nil) then
    for m:= 1 to 15 do                         { en orden de modelo }
    begin
      L:= nodo^.dato.modelos[m];
      while (L <> nil) do
      begin
        if (L^.dato.stock < 3) then
          AgregarAtras(res, ult, L^.dato);
        L:= L^.sig;
      end;
    end;
end;

{ Inciso c: RECURSIVO }
function StockUno (L: lista): integer;
begin
  if (L = nil) then
    StockUno:= 0
  else if (L^.dato.stock = 1) then
    StockUno:= 1 + StockUno(L^.sig)
  else
    StockUno:= StockUno(L^.sig);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  res: lista;
  marcaM: integer;
begin
  randomize;

  CargarRepuestos(a);                                         { a }

  write('Ingrese un codigo de marca: ');
  readln(marcaM);
  StockBajo(a, marcaM, res);                                  { b }
  writeln('Repuestos de la marca ', marcaM, ' con stock menor a 3:');
  InformarLista(res);

  writeln('Repuestos con stock igual a 1: ', StockUno(res));  { c }
end.