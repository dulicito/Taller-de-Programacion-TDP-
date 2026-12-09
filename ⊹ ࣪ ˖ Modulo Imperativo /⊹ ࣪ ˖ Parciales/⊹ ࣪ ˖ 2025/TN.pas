program ApellidoNombre;

{ P48 - Empresa gastronomica - entregas mayo 2025
  Turno N - 17/09/2025

  Una empresa gastronómica requiere el procesamiento de las entregas de comida
  realizadas a sus clientes durante el mes de mayo de 2025.
  a)  Implementar un módulo que lea entregas de comidas. De cada compra se lee
  código de comida, código de cliente, día y categoría de la entrega (de 1 a 5). La
  lectura finaliza con el código de cliente 0. Se sugiere utilizar el módulo
  leerEntrega(). Se deben retornar 2 estructuras de datos:
  i.  Un árbol binario de búsqueda ordenado por código de comida. Para cada código
  de comida deben almacenarse las entregas realizadas a ese código.
  ii.  Un vector que almacene, para cada categoría, la cantidad de entregas
  realizadas.
  b)  Implementar un módulo que reciba el árbol generado en a)i y dos códigos de
  comida y un valor entero. El módulo debe retornar la cantidad de entregas
  realizadas al cliente con código igual al valor ingresado para comidas con códigos
  entre los dos códigos ingresados (sin incluir).
  c)  Implementar un módulo recursivo que reciba el vector generado en a)ii y un valor
  entero. El módulo debe retornar si existe o no una categoría con cantidad de
  entregas igual al valor ingresado. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por codigo de comida con UN nodo por comida y la lista de sus
         entregas (arbol de listas).
     ii. Vector contador [1..5] (una posicion por categoria), en 0 antes de
         leer; por cada entrega se suma 1 en su categoria.
     El corte es codigo de cliente = 0: se lee primero.
  b) El codigo de comida ES la clave y el rango NO incluye los extremos
     -> poda con <= y >=. El cliente NO es la clave: en cada comida del rango
     se recorre su lista entera contando las entregas de ese cliente.
  c) "Si existe o no" -> funcion recursiva booleana sobre el vector.
     Caso base: me pase de la ultima posicion -> false. Si la posicion actual
     tiene el valor -> true y corta (no sigue buscando). Si no -> sigue con la
     posicion siguiente. }

type
  rangoCat = 1..5;

  entrega = record
              comida: integer;
              cliente: integer;
              dia: integer;
              categoria: rangoCat;
            end;

  lista = ^nodoLista;
  nodoLista = record
                dato: entrega;
                sig: lista;
              end;

  infoComida = record
                 comida: integer;
                 entregas: lista;
               end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoComida;
                HI: arbol;
                HD: arbol;
              end;

  vectorCat = array [rangoCat] of integer;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una entrega al azar. Primero el cliente, que es el corte. }
procedure leerEntrega (var e: entrega);
begin
  e.cliente:= random(300);                     { 0..299: puede salir el 0 }
  if (e.cliente <> 0) then
  begin
    e.comida:= random(40) + 1;                 { rango chico para que se repitan }
    e.dia:= random(31) + 1;
    e.categoria:= random(5) + 1;
  end;
end;

procedure AgregarAdelante (var L: lista; e: entrega);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= e;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por comida: si existe, agrega la entrega a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega la entrega }
procedure InsertarArbol (var a: arbol; e: entrega);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.comida:= e.comida;
    a^.dato.entregas:= nil;
    AgregarAdelante(a^.dato.entregas, e);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.comida = a^.dato.comida) then
    AgregarAdelante(a^.dato.entregas, e)
  else if (e.comida < a^.dato.comida) then
    InsertarArbol(a^.HI, e)
  else
    InsertarArbol(a^.HD, e);
end;

procedure InicializarVector (var v: vectorCat);
var
  c: rangoCat;
begin
  for c:= 1 to 5 do
    v[c]:= 0;
end;

{ Cuenta las entregas de un cliente recorriendo TODA la lista }
function ContarCliente (L: lista; cli: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.cliente = cli) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarCliente:= cant;
end;

{ Comidas entre c1 y c2 SIN incluirlas, con poda; suma las entregas del cliente }
function ContarEnRango (a: arbol; c1, c2, cli: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.comida <= c1) then
    ContarEnRango:= ContarEnRango(a^.HD, c1, c2, cli)        { muy chica (o igual): solo derecha }
  else if (a^.dato.comida >= c2) then
    ContarEnRango:= ContarEnRango(a^.HI, c1, c2, cli)        { muy grande (o igual): solo izquierda }
  else
    ContarEnRango:= ContarCliente(a^.dato.entregas, cli)
                    + ContarEnRango(a^.HI, c1, c2, cli)
                    + ContarEnRango(a^.HD, c1, c2, cli);
end;

{ RECURSIVO: true si alguna posicion desde pos hasta 5 tiene el valor }
function ExisteRecursivo (v: vectorCat; pos, valor: integer): boolean;
begin
  if (pos > 5) then
    ExisteRecursivo:= false                    { caso base: recorri todo y no estaba }
  else if (v[pos] = valor) then
    ExisteRecursivo:= true                     { lo encontre: corta }
  else
    ExisteRecursivo:= ExisteRecursivo(v, pos + 1, valor);
end;

procedure InformarVector (v: vectorCat);
var
  c: rangoCat;
begin
  for c:= 1 to 5 do
    writeln('  Categoria ', c, ': ', v[c], ' entregas');
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarEntregas (var a: arbol; var v: vectorCat);
var
  e: entrega;
begin
  a:= nil;
  InicializarVector(v);
  leerEntrega(e);
  while (e.cliente <> 0) do
  begin
    InsertarArbol(a, e);                                   { i }
    v[e.categoria]:= v[e.categoria] + 1;                   { ii }
    leerEntrega(e);
  end;
end;

{ Inciso b }
function EntregasDelCliente (a: arbol; c1, c2, cli: integer): integer;
begin
  EntregasDelCliente:= ContarEnRango(a, c1, c2, cli);
end;

{ Inciso c }
function ExisteCategoria (v: vectorCat; valor: integer): boolean;
begin
  ExisteCategoria:= ExisteRecursivo(v, 1, valor);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorCat;
  c1, c2, aux, cli, valor: integer;
begin
  randomize;

  CargarEntregas(a, v);                                       { a }
  writeln('Entregas por categoria:');
  InformarVector(v);

  write('Ingrese el primer codigo de comida: ');
  readln(c1);
  write('Ingrese el segundo codigo de comida: ');
  readln(c2);
  if (c1 > c2) then
  begin
    aux:= c1;
    c1:= c2;
    c2:= aux;
  end;
  write('Ingrese el codigo de cliente: ');
  readln(cli);
  writeln('Entregas al cliente ', cli, ' de comidas entre ', c1, ' y ', c2,
          ' (sin incluirlas): ', EntregasDelCliente(a, c1, c2, cli));   { b }

  write('Ingrese una cantidad de entregas: ');
  readln(valor);
  if ExisteCategoria(v, valor) then                           { c }
    writeln('Existe una categoria con ', valor, ' entregas')
  else
    writeln('No existe ninguna categoria con ', valor, ' entregas');
end.