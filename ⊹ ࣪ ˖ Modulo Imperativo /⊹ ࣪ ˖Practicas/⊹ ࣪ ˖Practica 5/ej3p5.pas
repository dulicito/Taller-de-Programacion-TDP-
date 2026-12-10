program ApellidoNombre;

{ Adicionales - Ejercicio 3 - PlayStation Store

  3) PlayStation Store requiere procesar las compras realizadas por sus clientes durante el año
  2025. Implementar un programa que implemente e invoque los siguientes módulos:
  a) Implementar un módulo que lea compras de videojuegos. De cada compra se lee
  código del videojuego, código de cliente y mes. La lectura finaliza con el código de
  cliente 0 (se sugiere utilizar el módulo para leer una compra, el cual se especifica más
  abajo) y se debe retornar un árbol binario de búsqueda ordenado por código de
  videojuego. En el árbol, para cada código de videojuego debe almacenarse una lista
  con código de cliente y mes perteneciente a cada compra.
  b) Implementar un módulo que reciba el árbol generado en el inciso a) y un código de
  videojuego. Este módulo debe retornar la lista de las compras de ese videojuego.
  c) Implementar un módulo recursivo que reciba la lista generada en el inciso b) y un mes.
  El módulo debe retornar la cantidad de clientes que compraron en el mes ingresado. }

{ DECISIONES:
  a) Arbol de listas por codigo de videojuego: UN nodo por juego y la lista de
     sus compras (cliente y mes; sin el codigo de juego, que ya esta en el
     nodo). Se usa el leerCompra que da la catedra. El corte es cliente = 0.
  b) El codigo de juego ES la clave -> se busca por un solo camino y se
     devuelve la LISTA de ese nodo (nil si no existe).
  c) RECURSIVO sobre la lista de b): cuenta las compras de ese mes (cada
     compra es de un cliente; se cuentan las compras del mes). }

type
  meses = 1..12;

  compra = record
             cod_vj: integer;
             cod_cli: integer;
             mes: meses;
           end;

  { Lo que se guarda en la lista (sin el codigo de juego) }
  compraLista = record
                  cod_cli: integer;
                  mes: meses;
                end;

  lista = ^nodoLista;
  nodoLista = record
                dato: compraLista;
                sig: lista;
              end;

  infoJuego = record
                cod_vj: integer;
                compras: lista;
              end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoJuego;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Modulo dado por la catedra }
procedure leerCompra (var c: compra);
begin
  c.cod_cli:= random(200);
  if (c.cod_cli <> 0) then
  begin
    c.mes:= random(12) + 1;
    c.cod_vj:= random(200) + 1000;
  end;
end;

procedure AgregarAdelante (var L: lista; d: compraLista);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= d;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por codigo de videojuego }
procedure InsertarArbol (var a: arbol; vj: integer; d: compraLista);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.cod_vj:= vj;
    a^.dato.compras:= nil;
    AgregarAdelante(a^.dato.compras, d);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (vj = a^.dato.cod_vj) then
    AgregarAdelante(a^.dato.compras, d)
  else if (vj < a^.dato.cod_vj) then
    InsertarArbol(a^.HI, vj, d)
  else
    InsertarArbol(a^.HD, vj, d);
end;

{ Busca un videojuego bajando por un solo camino }
function Buscar (a: arbol; vj: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (vj = a^.dato.cod_vj) then
    Buscar:= a
  else if (vj < a^.dato.cod_vj) then
    Buscar:= Buscar(a^.HI, vj)
  else
    Buscar:= Buscar(a^.HD, vj);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarCompras (var a: arbol);
var
  c: compra;
  d: compraLista;
begin
  a:= nil;
  leerCompra(c);
  while (c.cod_cli <> 0) do
  begin
    d.cod_cli:= c.cod_cli;
    d.mes:= c.mes;
    InsertarArbol(a, c.cod_vj, d);
    leerCompra(c);
  end;
end;

{ Inciso b }
function ComprasDeJuego (a: arbol; vj: integer): lista;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, vj);
  if (nodo = nil) then
    ComprasDeJuego:= nil
  else
    ComprasDeJuego:= nodo^.dato.compras;
end;

{ Inciso c: RECURSIVO sobre la lista }
function ClientesDelMes (L: lista; m: integer): integer;
begin
  if (L = nil) then
    ClientesDelMes:= 0
  else if (L^.dato.mes = m) then
    ClientesDelMes:= 1 + ClientesDelMes(L^.sig, m)
  else
    ClientesDelMes:= ClientesDelMes(L^.sig, m);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  vj, m: integer;
begin
  randomize;

  CargarCompras(a);                                           { a }

  write('Ingrese un codigo de videojuego (1000..1199): ');
  readln(vj);
  L:= ComprasDeJuego(a, vj);                                  { b }

  write('Ingrese un mes (1..12): ');
  readln(m);
  writeln('Clientes que compraron el juego ', vj, ' en el mes ', m, ': ',
          ClientesDelMes(L, m));                              { c }
end.