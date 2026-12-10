program ApellidoNombre;

{ Adicionales - Ejercicio 5 - Feria del Artesano

  5) La Feria del Artesano necesita implementar un programa para obtener estadísticas sobre
  las artesanías presentadas. En el programa se pide:
  a) Implementar un módulo que lea información de las artesanías. De cada artesanía se
  conoce: código de identificación de la artesanía, DNI del artesano y nombre del
  material base. La lectura finaliza con el valor 0 para el DNI. Este módulo debe retornar
  dos estructuras de datos:
  i) Un árbol binario de búsqueda ordenado por el DNI del artesano. Para cada DNI del
  artesano debe almacenarse la cantidad de artesanías correspondientes.
  ii) Una lista que almacene en cada nodo el nombre del material base y la cantidad
  total de artesanías de ese material.
  b) Implementar un módulo que reciba el árbol generado en el inciso a)i), y un DNI. El
  módulo debe retornar la cantidad de artesanos con DNI menor al DNI ingresado.
  c) Implementar un módulo recursivo que reciba la lista generada en el inciso a)ii) y
  retorne el nombre de material base con mayor cantidad de artesanías. }

{ DECISIONES:
  El nombre del material es TEXTO -> string.
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var).
     i.  ABB por DNI con UN nodo por artesano y su contador de artesanias.
     ii. Lista de (material, cantidad): como el material es un nombre y no un
         codigo, NO se puede usar un vector indexado por material. Por cada
         artesania se busca su material en la lista: si esta, se suma 1; si no
         esta, se agrega con cantidad 1.
     El corte es DNI = 0: se lee primero.
  b) El DNI ES la clave y se pide "menor" -> poda de un lado: si el DNI del
     nodo es >= al ingresado, solo se baja por HI. Se cuentan ARTESANOS
     (1 por nodo).
  c) RECURSIVO sobre la lista de ii): maximo por cantidad, guardando el
     nombre del material (dos parametros var). }

type
  artesania = record
                id: integer;
                dni: integer;
                material: string;
              end;

  { Estructura i) }
  infoArtesano = record
                   dni: integer;
                   cant: integer;
                 end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoArtesano;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura ii) }
  infoMaterial = record
                   material: string;
                   cant: integer;
                 end;

  listaMat = ^nodoMat;
  nodoMat = record
              dato: infoMaterial;
              sig: listaMat;
            end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function MaterialAlAzar: string;
begin
  case random(6) of
    0: MaterialAlAzar:= 'madera';
    1: MaterialAlAzar:= 'yeso';
    2: MaterialAlAzar:= 'ceramica';
    3: MaterialAlAzar:= 'vidrio';
    4: MaterialAlAzar:= 'lana';
    5: MaterialAlAzar:= 'carton';
  end;
end;

{ Genera una artesania al azar. Primero el DNI, que es el corte. }
procedure leerArtesania (var ar: artesania);
begin
  ar.dni:= random(200);                        { 0..199: puede salir el 0 }
  if (ar.dni <> 0) then
  begin
    ar.id:= random(10000) + 1;
    ar.material:= MaterialAlAzar;
  end;
end;

{ ABB por DNI: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; dni: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= dni;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (dni = a^.dato.dni) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (dni < a^.dato.dni) then
    InsertarArbol(a^.HI, dni)
  else
    InsertarArbol(a^.HD, dni);
end;

{ Si el material esta en la lista le suma 1; si no, lo agrega con 1 }
procedure SumarMaterial (var L: listaMat; mat: string);
var
  act, nuevo: listaMat;
begin
  act:= L;
  while (act <> nil) and (act^.dato.material <> mat) do
    act:= act^.sig;
  if (act <> nil) then
    act^.dato.cant:= act^.dato.cant + 1              { ya estaba }
  else
  begin
    new(nuevo);                                      { es nuevo: adelante }
    nuevo^.dato.material:= mat;
    nuevo^.dato.cant:= 1;
    nuevo^.sig:= L;
    L:= nuevo;
  end;
end;

{ Artesanos con DNI < dni, con poda de un lado }
function ContarMenores (a: arbol; dni: integer): integer;
begin
  if (a = nil) then
    ContarMenores:= 0
  else if (a^.dato.dni >= dni) then
    ContarMenores:= ContarMenores(a^.HI, dni)            { no cumple: solo izquierda }
  else
    ContarMenores:= 1 + ContarMenores(a^.HI, dni) + ContarMenores(a^.HD, dni);
end;

{ RECURSIVO sobre la lista: maximo por cantidad, guardando el material }
procedure MaximoRecursivo (L: listaMat; var maxCant: integer; var maxMat: string);
begin
  if (L <> nil) then
  begin
    if (L^.dato.cant > maxCant) then
    begin
      maxCant:= L^.dato.cant;
      maxMat:= L^.dato.material;
    end;
    MaximoRecursivo(L^.sig, maxCant, maxMat);
  end;
end;

procedure InformarMateriales (L: listaMat);
begin
  while (L <> nil) do
  begin
    writeln('  ', L^.dato.material, ': ', L^.dato.cant, ' artesanias');
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarArtesanias (var a: arbol; var L: listaMat);
var
  ar: artesania;
begin
  a:= nil;
  L:= nil;
  leerArtesania(ar);
  while (ar.dni <> 0) do
  begin
    InsertarArbol(a, ar.dni);                                  { i }
    SumarMaterial(L, ar.material);                             { ii }
    leerArtesania(ar);
  end;
end;

{ Inciso b }
function ArtesanosMenores (a: arbol; dni: integer): integer;
begin
  ArtesanosMenores:= ContarMenores(a, dni);
end;

{ Inciso c }
function MaterialMayor (L: listaMat): string;
var
  maxCant: integer;
  maxMat: string;
begin
  maxCant:= -1;
  maxMat:= '';
  MaximoRecursivo(L, maxCant, maxMat);
  MaterialMayor:= maxMat;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: listaMat;
  dni: integer;
begin
  randomize;

  CargarArtesanias(a, L);                                     { a }
  writeln('Artesanias por material:');
  InformarMateriales(L);

  write('Ingrese un DNI: ');
  readln(dni);
  writeln('Artesanos con DNI menor a ', dni, ': ', ArtesanosMenores(a, dni));   { b }

  writeln('Material con mas artesanias: ', MaterialMayor(L));                  { c }
end.