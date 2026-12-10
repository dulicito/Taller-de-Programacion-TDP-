program ApellidoNombre;

{ Adicionales - Ejercicio 9 - Biblioteca (mismo esquema que el parcial P41)

  9) Una biblioteca necesita implementar un programa para procesar la información de los
  libros que administra. De cada libro se conoce: ISBN, código del autor y código de género
  (de 1 a 15). En el programa se debe:
  a) Implementar un módulo que lea información de los libros y retorne una estructura de
  datos eficiente para la búsqueda por código de autor que contenga código de autor y
  una lista de todos sus libros. La lectura finaliza al ingresar un ISBN con el valor 0.
  b) Implementar un módulo que reciba la estructura generada en el inciso a), un código de
  autor y un código de género. El módulo debe retornar una lista que contenga un código
  de autor y la cantidad de libros para el código de género recibido, para cada autor cuyo
  código sea superior al código de autor recibido.
  c) Realizar un módulo recursivo que reciba la estructura generada en inciso b) y retorne
  cantidad y código de autor con mayor cantidad de libros. }

{ DECISIONES:
  a) "Eficiente para la busqueda por codigo de autor" -> ABB por codigo de autor.
     "Codigo de autor y una lista de todos sus libros" -> arbol de listas:
     UN nodo por autor, con la lista de sus libros. El corte es ISBN = 0.
  b) El codigo de autor ES la clave y se pide "superior" (un solo extremo,
     SIN incluirlo) -> poda de un lado: si el autor del nodo es <= al ingresado,
     solo se baja por la derecha. El genero NO es la clave: para cada autor que
     cumple se recorre su lista entera contando los libros de ese genero.
     Se agregan todos los autores superiores (aunque tengan 0 libros del genero).
     Con HD - nodo - HI y agregar adelante, la lista queda ordenada por autor.
  c) Recursivo sobre la LISTA del inciso b). Devuelve dos valores (cantidad y
     codigo) -> procedimiento con dos parametros var. }

type
  rangoGenero = 1..15;

  libro = record
            isbn: integer;
            autor: integer;
            genero: rangoGenero;
          end;

  lista = ^nodoLista;
  nodoLista = record
                dato: libro;
                sig: lista;
              end;

  infoAutor = record
                autor: integer;
                libros: lista;
              end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoAutor;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  autorCant = record
                autor: integer;
                cant: integer;
              end;

  listaAutores = ^nodoAutor;
  nodoAutor = record
                dato: autorCant;
                sig: listaAutores;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un libro al azar. Primero el ISBN, que es el corte. }
procedure leerLibro (var l: libro);
begin
  l.isbn:= random(1000);                       { 0..999: puede salir el 0 }
  if (l.isbn <> 0) then
  begin
    l.autor:= random(50) + 1;                  { rango chico para que se repitan }
    l.genero:= random(15) + 1;
  end;
end;

procedure AgregarAdelante (var L: lista; lib: libro);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= lib;
  nuevo^.sig:= L;
  L:= nuevo;
end;

procedure AgregarAdelanteAutor (var L: listaAutores; ac: autorCant);
var
  nuevo: listaAutores;
begin
  new(nuevo);
  nuevo^.dato:= ac;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por autor: si el autor existe, agrega el libro a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega el libro }
procedure InsertarArbol (var a: arbol; lib: libro);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.autor:= lib.autor;
    a^.dato.libros:= nil;
    AgregarAdelante(a^.dato.libros, lib);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (lib.autor = a^.dato.autor) then
    AgregarAdelante(a^.dato.libros, lib)
  else if (lib.autor < a^.dato.autor) then
    InsertarArbol(a^.HI, lib)
  else
    InsertarArbol(a^.HD, lib);
end;

{ Cuenta los libros de un genero recorriendo TODA la lista }
function ContarGenero (L: lista; g: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.genero = g) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarGenero:= cant;
end;

{ Autores con codigo > cod, con poda de un solo lado.
  Orden HD - nodo - HI con agregar adelante: lista ordenada por autor. }
procedure RecorrerMayores (a: arbol; cod, g: integer; var res: listaAutores);
var
  ac: autorCant;
begin
  if (a <> nil) then
  begin
    if (a^.dato.autor <= cod) then
      RecorrerMayores(a^.HD, cod, g, res)          { no cumple: solo derecha }
    else
    begin
      RecorrerMayores(a^.HD, cod, g, res);
      ac.autor:= a^.dato.autor;
      ac.cant:= ContarGenero(a^.dato.libros, g);
      AgregarAdelanteAutor(res, ac);
      RecorrerMayores(a^.HI, cod, g, res);
    end;
  end;
end;

{ Maximo RECURSIVO sobre la lista: actualiza maxCant y maxAutor }
procedure MaximoRecursivo (L: listaAutores; var maxCant, maxAutor: integer);
begin
  if (L <> nil) then
  begin
    if (L^.dato.cant > maxCant) then
    begin
      maxCant:= L^.dato.cant;
      maxAutor:= L^.dato.autor;
    end;
    MaximoRecursivo(L^.sig, maxCant, maxAutor);
  end;
end;

procedure InformarLista (L: listaAutores);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  Autor ', L^.dato.autor, ': ', L^.dato.cant, ' libros');
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarLibros (var a: arbol);
var
  lib: libro;
begin
  a:= nil;
  leerLibro(lib);
  while (lib.isbn <> 0) do
  begin
    InsertarArbol(a, lib);
    leerLibro(lib);
  end;
end;

{ Inciso b }
procedure AutoresMayores (a: arbol; cod, g: integer; var res: listaAutores);
begin
  res:= nil;
  RecorrerMayores(a, cod, g, res);
end;

{ Inciso c }
procedure AutorConMasLibros (L: listaAutores; var maxCant, maxAutor: integer);
begin
  maxCant:= -1;
  maxAutor:= 0;
  MaximoRecursivo(L, maxCant, maxAutor);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  res: listaAutores;
  cod, g, maxCant, maxAutor: integer;
begin
  randomize;

  CargarLibros(a);                                            { a }

  write('Ingrese un codigo de autor: ');
  readln(cod);
  write('Ingrese un codigo de genero (1..15): ');
  readln(g);
  AutoresMayores(a, cod, g, res);                             { b }
  writeln('Autores con codigo mayor a ', cod, ' y sus libros del genero ', g, ':');
  InformarLista(res);

  AutorConMasLibros(res, maxCant, maxAutor);                  { c }
  if (maxAutor = 0) then
    writeln('No hay autores en la lista')
  else
    writeln('Autor con mas libros: ', maxAutor, ' (', maxCant, ' libros)');
end.