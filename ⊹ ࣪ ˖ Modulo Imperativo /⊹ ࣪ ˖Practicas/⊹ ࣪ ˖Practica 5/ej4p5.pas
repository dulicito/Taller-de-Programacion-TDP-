program ApellidoNombre;

{ Adicionales - Ejercicio 4 - Feria del Libro

  4) La Feria del Libro necesita implementar un programa para obtener estadísticas sobre los
  libros presentados. El programa debe contener los siguientes módulos:
  a) Un módulo que lea información de los libros. De cada libro se conoce: ISBN, código del
  autor y código del género (1: literario, 2: filosofía, 3: biología, 4: arte, 5: computación,
  6: medicina, 7: ingeniería) . La lectura finaliza con el valor 0 para el ISBN (se sugiere
  utilizar el módulo para leer un libro que se especifica más abajo).
  Se debe retornar dos estructuras de datos:
  i) Un árbol binario de búsqueda ordenado por código de autor. Para cada código
  de autor debe almacenarse la cantidad de libros correspondientes al código.
  ii) Un vector que almacena para cada género, el código del género y la cantidad
  de libros del género.
  b) Implementar un módulo que reciba el vector generado en el inciso a) y lo ordene por
  cantidad de libros de mayor a menor.
  c) Implementar un módulo que retorne el nombre de género con mayor cantidad
  cantidad de libros.
  d) Implementar un módulo que reciba el árbol generado en el inciso a) y dos códigos de
  autores. El módulo debe retornar la cantidad total de libros correspondientes a los
  códigos de autores entre los dos códigos ingresados (incluidos ambos). }

{ DECISIONES:
  Mismo esquema que el parcial P27 (Feria del Libro, Turno E 2024).
  Se usa el leerLibro y el vector de nombres que da la catedra. El vector de
  la catedra pone "arte" en la posicion 3 y "biologia" en la 4, al reves del
  enunciado (3: biologia, 4: arte): se corrige segun el enunciado.
  a) UN solo modulo, DOS parametros var:
     i.  ABB por autor con contador de libros.
     ii. Vector [1..7] de registros (genero, cantidad). Antes de ordenar,
         v[g] es el genero g: se suma directo.
     El corte es ISBN = 0.
  b) Insercion por cantidad, de MAYOR a MENOR (var).
  c) Recibe el vector YA ORDENADO de b): el genero de mayor cantidad esta en
     la posicion 1; se retorna su nombre con el vector de nombres.
  d) El autor ES la clave y el rango INCLUYE los extremos -> poda con < y >,
     sumando los contadores (cantidad de LIBROS). }

const
  DIMF = 7;

type
  subGenero = 1..DIMF;

  libro = record
            isbn: integer;
            codAutor: integer;
            genero: subGenero;
          end;

  { Estructura i) }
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

  { Estructura ii) }
  infoGenero = record
                 genero: subGenero;
                 cant: integer;
               end;

  vectorGeneros = array [subGenero] of infoGenero;

const
  { Vector de nombres de la catedra, con el orden corregido segun el enunciado }
  nombres: array [subGenero] of string = ('literario', 'filosofia', 'biologia',
                                          'arte', 'computacion', 'medicina',
                                          'ingenieria');


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Modulo dado por la catedra }
procedure leerLibro (var l: libro);
begin
  l.isbn:= random(1000);
  if (l.isbn <> 0) then
  begin
    l.codAutor:= random(300) + 100;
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

procedure InicializarVector (var v: vectorGeneros);
var
  i: subGenero;
begin
  for i:= 1 to DIMF do
  begin
    v[i].genero:= i;
    v[i].cant:= 0;
  end;
end;

{ Suma los libros de los autores entre c1 y c2 (INCLUIDOS), con poda }
function SumarEnRango (a: arbol; c1, c2: integer): integer;
begin
  if (a = nil) then
    SumarEnRango:= 0
  else if (a^.dato.autor < c1) then
    SumarEnRango:= SumarEnRango(a^.HD, c1, c2)
  else if (a^.dato.autor > c2) then
    SumarEnRango:= SumarEnRango(a^.HI, c1, c2)
  else
    SumarEnRango:= a^.dato.cant + SumarEnRango(a^.HI, c1, c2) + SumarEnRango(a^.HD, c1, c2);
end;

procedure InformarVector (v: vectorGeneros);
var
  i: subGenero;
begin
  for i:= 1 to DIMF do
    writeln('  ', nombres[v[i].genero], ': ', v[i].cant, ' libros');
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarLibros (var a: arbol; var v: vectorGeneros);
var
  l: libro;
begin
  a:= nil;
  InicializarVector(v);
  leerLibro(l);
  while (l.isbn <> 0) do
  begin
    InsertarArbol(a, l.codAutor);                              { i }
    v[l.genero].cant:= v[l.genero].cant + 1;                   { ii }
    leerLibro(l);
  end;
end;

{ Inciso b: INSERCION por cantidad, de MAYOR a MENOR }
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

{ Inciso c: con el vector ya ordenado, el mayor esta en la posicion 1 }
function GeneroMayor (v: vectorGeneros): string;
begin
  GeneroMayor:= nombres[v[1].genero];
end;

{ Inciso d }
function LibrosEntreAutores (a: arbol; c1, c2: integer): integer;
begin
  LibrosEntreAutores:= SumarEnRango(a, c1, c2);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorGeneros;
  c1, c2, aux: integer;
begin
  randomize;

  CargarLibros(a, v);                                         { a }

  OrdenarDescendente(v);                                      { b }
  writeln('Libros por genero (de mayor a menor):');
  InformarVector(v);

  writeln('Genero con mas libros: ', GeneroMayor(v));         { c }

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
          LibrosEntreAutores(a, c1, c2));                     { d }
end.