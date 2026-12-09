program ApellidoNombre;

{ P24 - Gastronomia - entregas 2022
  Turno P - 09/09/2024

  Una empresa de gastronomía [necesita] procesar las entregas de comida realizadas a
  sus clientes durante el año 2022.
  a)  Implementar un módulo que lea entregas de comidas. De cada compra se lee
  código de comida, código de cliente y categoría de la entrega ('Full', 'Super',
  'Media', 'Normal', 'Basica'). La lectura finaliza con el código de cliente 0. Se
  sugiere utilizar el módulo leerEntrega(). Se deben retornar 2 estructuras de datos:
  i.  Un árbol binario de búsqueda ordenado por código de comida. Para cada código
  de comida debe almacenarse la cantidad de entregas realizadas a ese código
  entre todos los clientes.
  ii.  Un vector que almacene en cada posición el nombre de la categoría y la
  cantidad de entregas realizadas para esa categoría.
  b)  Implementar un módulo que reciba el árbol generado en a) y un código de comida.
  El módulo debe retornar la cantidad de entregas realizadas al código de comida
  ingresado.
  c)  Implementar un módulo que reciba el vector generado en a), lo ordene por
  cantidad de entregas de menor a mayor y retorne la categoría con mayor cantidad
  de entregas. }

{ DECISIONES:
  Las categorias son palabras y solo se usan tipos integer, real, char y
  boolean: cada categoria se representa con su INICIAL (char), porque las
  cinco empiezan con letras distintas: F(ull), S(uper), M(edia), N(ormal),
  B(asica).
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por codigo de comida con UN nodo por comida. No pide guardar
         las entregas, solo CUANTAS: el nodo tiene codigo y contador.
     ii. Vector [1..5] de registros (categoria, cantidad). El indice NO puede
         ser la categoria porque en c) el vector se ORDENA y las posiciones se
         mueven: por eso cada posicion guarda su categoria. Antes de leer, cada
         posicion tiene su letra y cantidad 0. Para saber en que posicion sumar
         se busca la letra en el vector.
     El corte es cliente = 0: se lee primero.
  b) El codigo de comida ES la clave -> se busca por un solo camino y se
     devuelve el contador de ese nodo (0 si la comida no existe).
  c) Ordenacion por insercion del vector por cantidad, de MENOR a MAYOR
     (var, porque lo modifica). Ya ordenado, la categoria con mayor cantidad
     esta en la ULTIMA posicion (5). }

const
  DIMF = 5;

type
  rangoCat = 1..DIMF;

  entrega = record
              comida: integer;
              cliente: integer;
              categoria: char;                 { 'F','S','M','N','B' }
            end;

  { Arbol del inciso a) i }
  infoComida = record
                 comida: integer;
                 cant: integer;
               end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoComida;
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
    5: LetraCategoria:= 'B';
  end;
end;

{ Genera una entrega al azar. Primero el cliente, que es el corte. }
procedure leerEntrega (var e: entrega);
begin
  e.cliente:= random(200);                     { 0..199: puede salir el 0 }
  if (e.cliente <> 0) then
  begin
    e.comida:= random(100) + 1;                { rango chico para que se repitan }
    e.categoria:= LetraCategoria(random(5) + 1);
  end;
end;

{ ABB por codigo de comida: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; comida: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.comida:= comida;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (comida = a^.dato.comida) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (comida < a^.dato.comida) then
    InsertarArbol(a^.HI, comida)
  else
    InsertarArbol(a^.HD, comida);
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

{ Busca una comida bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; comida: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (comida = a^.dato.comida) then
    Buscar:= a
  else if (comida < a^.dato.comida) then
    Buscar:= Buscar(a^.HI, comida)
  else
    Buscar:= Buscar(a^.HD, comida);
end;

{ Ordenacion por INSERCION, por cantidad de MENOR a MAYOR }
procedure OrdenarAscendente (var v: vectorCat);
var
  i, j: integer;
  act: infoCat;
begin
  for i:= 2 to DIMF do
  begin
    act:= v[i];
    j:= i - 1;
    while (j > 0) and (v[j].cant > act.cant) do     { > : ascendente }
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
    'B': write('Basica');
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
    writeln(': ', v[i].cant, ' entregas');
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarEntregas (var a: arbol; var v: vectorCat);
var
  e: entrega;
  pos: integer;
begin
  a:= nil;
  InicializarVector(v);
  leerEntrega(e);
  while (e.cliente <> 0) do
  begin
    InsertarArbol(a, e.comida);                                { i }
    pos:= PosicionCategoria(v, e.categoria);                   { ii }
    v[pos].cant:= v[pos].cant + 1;
    leerEntrega(e);
  end;
end;

{ Inciso b }
function EntregasDeComida (a: arbol; comida: integer): integer;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, comida);
  if (nodo = nil) then
    EntregasDeComida:= 0
  else
    EntregasDeComida:= nodo^.dato.cant;
end;

{ Inciso c }
function CategoriaMayor (var v: vectorCat): char;
begin
  OrdenarAscendente(v);
  CategoriaMayor:= v[DIMF].categoria;          { la ultima es la de mayor cantidad }
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorCat;
  comida: integer;
  mayor: char;
begin
  randomize;

  CargarEntregas(a, v);                                       { a }
  writeln('Entregas por categoria:');
  InformarVector(v);

  write('Ingrese un codigo de comida: ');
  readln(comida);
  writeln('Entregas de la comida ', comida, ': ',
          EntregasDeComida(a, comida));                       { b }

  mayor:= CategoriaMayor(v);                                  { c }
  writeln('Vector ordenado de menor a mayor:');
  InformarVector(v);
  write('Categoria con mayor cantidad de entregas: ');
  EscribirCategoria(mayor);
  writeln;
end.