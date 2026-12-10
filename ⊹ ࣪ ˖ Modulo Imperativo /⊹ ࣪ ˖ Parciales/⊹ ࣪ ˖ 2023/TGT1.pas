program ApellidoNombre;

{ P07 - Biblioteca Sarmiento - prestamos
  Turno G - Tema 1 - 18/09/2023

  La biblioteca Sarmiento necesita un sistema para obtener estadísticas sobre los libros
  prestados. De cada préstamo se conoce: el número de préstamo, ISBN del libro y
  código de socio. La lectura finaliza con código de socio 0 y todos los préstamos
  realizados a un mismo socio se leen consecutivamente.
  a)  Implementar un módulo que lea la información de los préstamos y genere:
  i.  Una estructura de datos eficiente para la búsqueda por ISBN del libro.
  ii.  Una estructura donde se almacenen códigos de socios junto a su cantidad de
  préstamos.
  b)  Implementar un módulo que reciba la estructura generada en a) y un ISBN y
  retorne la cantidad de préstamos de ese ISBN.
  c)  Realizar un módulo recursivo que reciba la estructura generada en a) ii y un valor X
  y retorne la cantidad de socios con cantidad de préstamos superior al valor X. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var).
     i.  "Eficiente para la busqueda por ISBN" -> ABB por ISBN con UN prestamo
         por nodo; los ISBN repetidos van a la DERECHA.
     ii. "Los prestamos de un mismo socio se leen consecutivamente" -> CORTE
         DE CONTROL por socio: mientras el socio no cambie se cuentan sus
         prestamos; cuando cambia, se agrega (socio, cantidad) a una lista.
         No hace falta buscar al socio: nunca vuelve a aparecer.
     El corte es socio = 0: se lee primero.
  b) El ISBN ES la clave -> se baja por un solo camino. Como los iguales van a
     la derecha, al encontrar uno se cuenta 1 y se sigue SOLO por la derecha
     (todos los repetidos estan en ese lado).
  c) RECURSIVO sobre la LISTA de a) ii: cuenta los socios con cantidad > X. }

type
  prestamo = record
               numero: integer;
               isbn: integer;
               socio: integer;
             end;

  { Estructura del inciso a) i }
  arbol = ^nodoArbol;
  nodoArbol = record
                dato: prestamo;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso a) ii }
  socioCant = record
                socio: integer;
                cant: integer;
              end;

  listaSocios = ^nodoSocio;
  nodoSocio = record
                dato: socioCant;
                sig: listaSocios;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un prestamo al azar respetando que los de un mismo socio vengan
  SEGUIDOS: "socioAct" recuerda el socio actual entre llamadas. Cada tanto
  pasa al socio siguiente y cada tanto devuelve 0 (corte). }
procedure leerPrestamo (var p: prestamo; var socioAct: integer);
var
  x: integer;
begin
  x:= random(100);
  if (x < 3) then
    p.socio:= 0                                { corte }
  else
  begin
    if (x < 30) then
      socioAct:= socioAct + random(5) + 1;     { cambia de socio (siempre a uno nuevo) }
    p.socio:= socioAct;
    p.numero:= random(10000) + 1;
    p.isbn:= random(50) + 1;                   { rango chico para que se repitan }
  end;
end;

{ ABB por ISBN, repetidos a la DERECHA }
procedure InsertarArbol (var a: arbol; p: prestamo);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= p;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (p.isbn < a^.dato.isbn) then
    InsertarArbol(a^.HI, p)
  else
    InsertarArbol(a^.HD, p);
end;

procedure AgregarAdelante (var L: listaSocios; sc: socioCant);
var
  nuevo: listaSocios;
begin
  new(nuevo);
  nuevo^.dato:= sc;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Cuenta los nodos con ese ISBN bajando por UN solo camino:
  los repetidos estan siempre a la derecha del primero que se encuentra }
function ContarISBN (a: arbol; isbn: integer): integer;
begin
  if (a = nil) then
    ContarISBN:= 0
  else if (isbn = a^.dato.isbn) then
    ContarISBN:= 1 + ContarISBN(a^.HD, isbn)            { igual: cuento y sigo a la derecha }
  else if (isbn < a^.dato.isbn) then
    ContarISBN:= ContarISBN(a^.HI, isbn)
  else
    ContarISBN:= ContarISBN(a^.HD, isbn);
end;

{ RECURSIVO sobre la lista: cuenta los socios con cantidad > x }
function ContarSuperiores (L: listaSocios; x: integer): integer;
begin
  if (L = nil) then
    ContarSuperiores:= 0
  else if (L^.dato.cant > x) then
    ContarSuperiores:= 1 + ContarSuperiores(L^.sig, x)
  else
    ContarSuperiores:= ContarSuperiores(L^.sig, x);
end;

procedure InformarLista (L: listaSocios);
begin
  while (L <> nil) do
  begin
    writeln('  Socio ', L^.dato.socio, ': ', L^.dato.cant, ' prestamos');
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: corte de control por socio, arma las DOS estructuras }
procedure CargarPrestamos (var a: arbol; var L: listaSocios);
var
  p: prestamo;
  sc: socioCant;
  socioAct: integer;
begin
  a:= nil;
  L:= nil;
  socioAct:= 1;
  leerPrestamo(p, socioAct);
  while (p.socio <> 0) do
  begin
    sc.socio:= p.socio;                                     { socio actual }
    sc.cant:= 0;
    while (p.socio <> 0) and (p.socio = sc.socio) do        { mismo socio }
    begin
      InsertarArbol(a, p);                                  { i }
      sc.cant:= sc.cant + 1;
      leerPrestamo(p, socioAct);
    end;
    AgregarAdelante(L, sc);                                 { ii: cambio de socio }
  end;
end;

{ Inciso b }
function PrestamosDeISBN (a: arbol; isbn: integer): integer;
begin
  PrestamosDeISBN:= ContarISBN(a, isbn);
end;

{ Inciso c }
function SociosSuperiores (L: listaSocios; x: integer): integer;
begin
  SociosSuperiores:= ContarSuperiores(L, x);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: listaSocios;
  isbn, x: integer;
begin
  randomize;

  CargarPrestamos(a, L);                                      { a }
  writeln('Prestamos por socio:');
  InformarLista(L);

  write('Ingrese un ISBN: ');
  readln(isbn);
  writeln('Prestamos del ISBN ', isbn, ': ', PrestamosDeISBN(a, isbn));   { b }

  write('Ingrese un valor X: ');
  readln(x);
  writeln('Socios con mas de ', x, ' prestamos: ', SociosSuperiores(L, x));   { c }
end.