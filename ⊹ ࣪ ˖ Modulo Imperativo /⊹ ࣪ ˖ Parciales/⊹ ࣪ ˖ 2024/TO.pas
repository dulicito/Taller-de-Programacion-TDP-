program ApellidoNombre;

{ P25 - PlayStation Store - categorias
  Turno O - 2024 (compras 2023)

  PlayStation Store requiere procesar las compras realizadas por sus clientes durante el
  año 2023.
  a)  Implementar un módulo que lea compras de videojuegos. De cada compra se lee
  código del videojuego, código de cliente y categoría del videojuego ('Full', 'Super',
  'Media', 'Normal', 'Estandar'). La lectura finaliza con el código de cliente 0. Se
  sugiere utilizar el módulo leerCompra(). Se deben retornar 2 estructuras de datos:
  i.  Un árbol binario de búsqueda ordenado por código de videojuego. Para cada
  código de videojuego debe almacenarse la cantidad de compras realizadas a
  ese código entre todos los clientes.
  ii.  Un vector que almacene en cada posición la categoría y la cantidad de
  compras realizadas en la categoría.
  b)  Implementar un módulo que reciba el árbol generado en a) y un código de
  videojuego. El módulo debe retornar la cantidad de videojuegos con código
  superior al ingresado.
  c)  Implementar un módulo que reciba el vector generado en a), lo ordene por
  cantidad de mayor a menor y retorne la categoría de videojuego con menor
  cantidad. }

{ DECISIONES:
  Las categorias son palabras y solo se usan tipos integer, real, char y
  boolean: cada categoria se representa con su INICIAL (char), porque las
  cinco empiezan con letras distintas: F(ull), S(uper), M(edia), N(ormal),
  E(standar).
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por codigo de videojuego con UN nodo por juego. No pide guardar
         las compras, solo CUANTAS: el nodo tiene codigo y contador.
     ii. Vector [1..5] de registros (categoria, cantidad). El indice NO puede
         ser la categoria porque en c) el vector se ORDENA y las posiciones se
         mueven: por eso cada posicion guarda su categoria. Antes de leer, cada
         posicion tiene su letra y cantidad 0. Para saber en que posicion sumar
         se busca la letra en el vector.
     El corte es cliente = 0: se lee primero.
  b) El codigo ES la clave y se pide "superior" (un solo extremo, sin
     incluirlo) -> poda de un lado: si el codigo del nodo es <= al ingresado,
     solo se baja por HD. Se pide la cantidad de VIDEOJUEGOS (no de compras):
     cada nodo que cumple suma 1.
  c) Ordenacion por insercion del vector por cantidad, de MAYOR a MENOR
     (var, porque lo modifica). Ya ordenado, la categoria con menor cantidad
     esta en la ULTIMA posicion (5). }

const
  DIMF = 5;

type
  rangoCat = 1..DIMF;

  compra = record
             juego: integer;
             cliente: integer;
             categoria: char;                  { 'F','S','M','N','E' }
           end;

  { Arbol del inciso a) i }
  infoJuego = record
                juego: integer;
                cant: integer;
              end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoJuego;
                HI: arbol;
                HD: arbol;
              end;

  { Vector del inciso a) ii }
  infoCat = record
              categoria: char;
              cant: integer;
            end;

  vectorCat = array [rangoCat] of infoCat;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Devuelve la inicial de una categoria segun un numero 1..5 }
function LetraCategoria (n: integer): char;
begin
  case n of
    1: LetraCategoria:= 'F';
    2: LetraCategoria:= 'S';
    3: LetraCategoria:= 'M';
    4: LetraCategoria:= 'N';
    5: LetraCategoria:= 'E';
  end;
end;

{ Genera una compra al azar. Primero el cliente, que es el corte. }
procedure leerCompra (var c: compra);
begin
  c.cliente:= random(200);                     { 0..199: puede salir el 0 }
  if (c.cliente <> 0) then
  begin
    c.juego:= random(100) + 1;                 { rango chico para que se repitan }
    c.categoria:= LetraCategoria(random(5) + 1);
  end;
end;

{ ABB por codigo de juego: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; juego: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.juego:= juego;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (juego = a^.dato.juego) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (juego < a^.dato.juego) then
    InsertarArbol(a^.HI, juego)
  else
    InsertarArbol(a^.HD, juego);
end;

{ Cada posicion guarda su letra y cantidad 0 }
procedure InicializarVector (var v: vectorCat);
var
  i: rangoCat;
begin
  for i:= 1 to DIMF do
  begin
    v[i].categoria:= LetraCategoria(i);
    v[i].cant:= 0;
  end;
end;

{ Busca la posicion de una categoria en el vector }
function PosicionCategoria (v: vectorCat; cat: char): integer;
var
  i: integer;
begin
  i:= 1;
  while (i <= DIMF) and (v[i].categoria <> cat) do
    i:= i + 1;
  PosicionCategoria:= i;
end;

{ Cuenta los videojuegos con codigo > cod, con poda de un lado }
function ContarMayores (a: arbol; cod: integer): integer;
begin
  if (a = nil) then
    ContarMayores:= 0
  else if (a^.dato.juego <= cod) then
    ContarMayores:= ContarMayores(a^.HD, cod)        { no cumple: solo derecha }
  else
    ContarMayores:= 1 + ContarMayores(a^.HI, cod) + ContarMayores(a^.HD, cod);
end;

{ Ordenacion por INSERCION, por cantidad de MAYOR a MENOR }
procedure OrdenarDescendente (var v: vectorCat);
var
  i, j: integer;
  act: infoCat;
begin
  for i:= 2 to DIMF do
  begin
    act:= v[i];
    j:= i - 1;
    while (j > 0) and (v[j].cant < act.cant) do     { < : descendente }
    begin
      v[j + 1]:= v[j];
      j:= j - 1;
    end;
    v[j + 1]:= act;
  end;
end;

{ Muestra el nombre completo de una categoria a partir de su inicial }
procedure EscribirCategoria (cat: char);
begin
  case cat of
    'F': write('Full');
    'S': write('Super');
    'M': write('Media');
    'N': write('Normal');
    'E': write('Estandar');
  end;
end;

procedure InformarVector (v: vectorCat);
var
  i: rangoCat;
begin
  for i:= 1 to DIMF do
  begin
    write('  ');
    EscribirCategoria(v[i].categoria);
    writeln(': ', v[i].cant, ' compras');
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarCompras (var a: arbol; var v: vectorCat);
var
  c: compra;
  pos: integer;
begin
  a:= nil;
  InicializarVector(v);
  leerCompra(c);
  while (c.cliente <> 0) do
  begin
    InsertarArbol(a, c.juego);                                 { i }
    pos:= PosicionCategoria(v, c.categoria);                   { ii }
    v[pos].cant:= v[pos].cant + 1;
    leerCompra(c);
  end;
end;

{ Inciso b }
function JuegosMayores (a: arbol; cod: integer): integer;
begin
  JuegosMayores:= ContarMayores(a, cod);
end;

{ Inciso c }
function CategoriaMenor (var v: vectorCat): char;
begin
  OrdenarDescendente(v);
  CategoriaMenor:= v[DIMF].categoria;          { la ultima es la de menor cantidad }
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorCat;
  cod: integer;
  menor: char;
begin
  randomize;

  CargarCompras(a, v);                                        { a }
  writeln('Compras por categoria:');
  InformarVector(v);

  write('Ingrese un codigo de videojuego: ');
  readln(cod);
  writeln('Videojuegos con codigo mayor a ', cod, ': ',
          JuegosMayores(a, cod));                             { b }

  menor:= CategoriaMenor(v);                                  { c }
  writeln('Vector ordenado de mayor a menor:');
  InformarVector(v);
  write('Categoria con menor cantidad de compras: ');
  EscribirCategoria(menor);
  writeln;
end.