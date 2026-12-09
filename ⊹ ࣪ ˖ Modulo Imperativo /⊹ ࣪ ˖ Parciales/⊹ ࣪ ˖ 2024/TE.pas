program ApellidoNombre;

{ P27 - Feria del Libro
  Turno E - 10/09/2024

  La Feria del Libro necesita un sistema para obtener estadísticas sobre los libros
  presentados.
  a)  Implementar un módulo que lea la información de los libros. De cada libro se
  conoce: ISBN, código del autor y código del género (1: literario, 2: filosofía, 3:
  biología, 4: arte, 5: computación, 6: medicina, 7: ingeniería). La lectura finaliza
  con el valor 0 para el ISBN. Se sugiere utilizar el módulo leerLibro(). El módulo
  debe retornar dos estructuras:
  i.  Un árbol binario de búsqueda ordenado por código de autor. Para cada código
  de autor debe almacenarse la cantidad de libros correspondientes al código.
  ii.  Un vector que almacene para cada género, el código del género y la cantidad
  de libros del género.
  b)  Implementar un módulo que reciba el vector generado en a), lo ordene por
  cantidad de libros de mayor a menor y retorne el nombre de género con mayor
  cantidad de libros.
  c)  Implementar un módulo que reciba el árbol generado en a) y dos códigos. El
  módulo debe retornar la cantidad total de libros correspondientes a los códigos de
  autores entre los dos códigos ingresados (incluidos ambos). }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por codigo de autor con UN nodo por autor. No pide guardar los
         libros, solo CUANTOS: el nodo tiene codigo y contador.
     ii. Vector [1..7] de registros (codigo de genero, cantidad). Cada posicion
         guarda su codigo porque en b) el vector se ORDENA y las posiciones se
         mueven. Antes de leer, v[i] tiene codigo i y cantidad 0. Mientras se
         carga el vector todavia no esta ordenado, asi que la posicion del
         genero g es g: se suma directo en v[g].
     El corte es ISBN = 0: se lee primero.
  b) Ordenacion por insercion del vector por cantidad, de MAYOR a MENOR
     (var, porque lo modifica). Ya ordenado, el genero con mayor cantidad esta
     en la PRIMERA posicion. Se retorna su codigo (los nombres son texto y
     solo se usan integer, real, char y boolean); el nombre se muestra con un
     modulo que traduce el codigo.
  c) El codigo de autor ES la clave y el rango INCLUYE los extremos
     -> poda con < y >. Se suman los contadores (cantidad de LIBROS). }

const
  DIMF = 7;

type
  rangoGenero = 1..DIMF;

  libro = record
            isbn: integer;
            autor: integer;
            genero: rangoGenero;
          end;

  { Arbol del inciso a) i }
  infoAutor = record
                autor: integer;
                cant: integer;
              end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoAutor;
                HI: arbol;
                HD: arbol;
              end;

  { Vector del inciso a) ii }
  infoGenero = record
                 genero: rangoGenero;
                 cant: integer;
               end;

  vectorGeneros = array [rangoGenero] of infoGenero;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un libro al azar. Primero el ISBN, que es el corte. }
procedure leerLibro (var l: libro);
begin
  l.isbn:= random(1000);                       { 0..999: puede salir el 0 }
  if (l.isbn <> 0) then
  begin
    l.autor:= random(100) + 1;                 { rango chico para que se repitan }
    l.genero:= random(7) + 1;
  end;
end;

{ ABB por autor: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; autor: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.autor:= autor;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (autor = a^.dato.autor) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (autor < a^.dato.autor) then
    InsertarArbol(a^.HI, autor)
  else
    InsertarArbol(a^.HD, autor);
end;

{ Cada posicion guarda su codigo de genero y cantidad 0 }
procedure InicializarVector (var v: vectorGeneros);
var
  i: rangoGenero;
begin
  for i:= 1 to DIMF do
  begin
    v[i].genero:= i;
    v[i].cant:= 0;
  end;
end;

{ Ordenacion por INSERCION, por cantidad de MAYOR a MENOR }
procedure OrdenarDescendente (var v: vectorGeneros);
var
  i, j: integer;
  act: infoGenero;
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

{ Suma los libros de los autores entre c1 y c2 (INCLUIDOS), con poda }
function SumarEnRango (a: arbol; c1, c2: integer): integer;
begin
  if (a = nil) then
    SumarEnRango:= 0
  else if (a^.dato.autor < c1) then
    SumarEnRango:= SumarEnRango(a^.HD, c1, c2)          { muy chico: solo derecha }
  else if (a^.dato.autor > c2) then
    SumarEnRango:= SumarEnRango(a^.HI, c1, c2)          { muy grande: solo izquierda }
  else
    SumarEnRango:= a^.dato.cant + SumarEnRango(a^.HI, c1, c2) + SumarEnRango(a^.HD, c1, c2);
end;

{ Muestra el nombre de un genero a partir de su codigo }
procedure EscribirGenero (g: integer);
begin
  case g of
    1: write('literario');
    2: write('filosofia');
    3: write('biologia');
    4: write('arte');
    5: write('computacion');
    6: write('medicina');
    7: write('ingenieria');
  end;
end;

procedure InformarVector (v: vectorGeneros);
var
  i: rangoGenero;
begin
  for i:= 1 to DIMF do
  begin
    write('  ');
    EscribirGenero(v[i].genero);
    writeln(': ', v[i].cant, ' libros');
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarLibros (var a: arbol; var v: vectorGeneros);
var
  l: libro;
begin
  a:= nil;
  InicializarVector(v);
  leerLibro(l);
  while (l.isbn <> 0) do
  begin
    InsertarArbol(a, l.autor);                                 { i }
    v[l.genero].cant:= v[l.genero].cant + 1;                   { ii }
    leerLibro(l);
  end;
end;

{ Inciso b }
function GeneroMayor (var v: vectorGeneros): integer;
begin
  OrdenarDescendente(v);
  GeneroMayor:= v[1].genero;                   { la primera es la de mayor cantidad }
end;

{ Inciso c }
function LibrosEntreAutores (a: arbol; c1, c2: integer): integer;
begin
  LibrosEntreAutores:= SumarEnRango(a, c1, c2);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorGeneros;
  c1, c2, aux, mayor: integer;
begin
  randomize;

  CargarLibros(a, v);                                         { a }
  writeln('Libros por genero:');
  InformarVector(v);

  mayor:= GeneroMayor(v);                                     { b }
  writeln('Vector ordenado de mayor a menor:');
  InformarVector(v);
  write('Genero con mayor cantidad de libros: ');
  EscribirGenero(mayor);
  writeln;

  write('Ingrese el primer codigo de autor: ');
  readln(c1);
  write('Ingrese el segundo codigo de autor: ');
  readln(c2);
  if (c1 > c2) then
  begin
    aux:= c1;
    c1:= c2;
    c2:= aux;
  end;
  writeln('Libros de autores entre ', c1, ' y ', c2, ' (incluidos): ',
          LibrosEntreAutores(a, c1, c2));                     { c }
end.