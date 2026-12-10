program ApellidoNombre;

{ Final - Mesa agosto - 22/08/2025 - Encomiendas por ciudad

  Una empresa de transportes de encomiendas desea analizar la información de las encomiendas
  transportadas durante 2025. De cada encomienda transportada se conoce: DNI del emisor, DNI
  del receptor, ciudad de destino y peso de la encomienda en gramos. Realice un programa que
  contenga e invoque a:
  a. Un módulo que lea la información de las encomiendas y retorne una estructura eficiente
  para buscar por ciudad de destino, que guarde para cada ciudad la suma de los pesos de todas
  las encomiendas y la cantidad total de encomiendas. La lectura finaliza al leer una encomienda
  con peso 0.
  b. Un módulo que reciba la estructura generada en a) y un valor X, y retorne una lista con toda
  la información de las ciudades cuya cantidad total de encomiendas recibidas sea mayor a X. La
  lista debe quedar ordenada por suma de pesos.
  c. Un módulo que reciba la estructura generada en a) y un nombre N, y retorne toda la
  información de la ciudad llamada N. Considere que el nombre de ciudad puede no existir y que
  no existen dos ciudades con el mismo nombre. }

{ DECISIONES:
  La ciudad es TEXTO -> string (y es la clave del arbol).
  El peso de UNA encomienda es integer (gramos). La SUMA de pesos de una ciudad
  puede pasar el maximo de integer (32767) -> la suma se guarda en un real.
  a) "Eficiente para buscar por ciudad" -> ABB por ciudad con UN nodo por
     ciudad. "Para cada ciudad la suma de pesos y la cantidad" -> el nodo
     guarda ciudad, acumulador y contador (los DNI no se guardan: el
     enunciado no los pide en la estructura). Si la ciudad existe se suma el
     peso y 1; si no, se crea con el peso y 1.
     El corte es peso = 0: se lee primero el peso y si es 0 no se lee el resto.
  b) La cantidad NO es la clave -> recorrido COMPLETO. "Mayor a X" -> estricto
     (cant > X). "Ordenada por suma de pesos" (NO es la clave) -> insertar
     ORDENADO por suma, de menor a mayor.
  c) La ciudad ES la clave -> busqueda por UN SOLO camino. Las ciudades no se
     repiten, asi que la primera que coincide es la buscada. "Puede no
     existir" -> se devuelve un boolean (existe) junto con la informacion. }

type
  encomienda = record
                 dniEmisor: integer;
                 dniReceptor: integer;
                 ciudad: string;
                 peso: integer;
               end;

  infoCiudad = record
                 ciudad: string;
                 sumaPesos: real;
                 cant: integer;
               end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCiudad;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: infoCiudad;
                sig: lista;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function CiudadAlAzar: string;
var
  x: integer;
begin
  x:= random(6);
  if (x = 0) then
    CiudadAlAzar:= 'La Plata'
  else if (x = 1) then
    CiudadAlAzar:= 'Cordoba'
  else if (x = 2) then
    CiudadAlAzar:= 'Rosario'
  else if (x = 3) then
    CiudadAlAzar:= 'Mendoza'
  else if (x = 4) then
    CiudadAlAzar:= 'Salta'
  else
    CiudadAlAzar:= 'Neuquen';
end;

{ Genera una encomienda al azar. Primero el peso, que es el corte:
  random(5000) puede dar 0. }
procedure leerEncomienda (var e: encomienda);
begin
  e.peso:= random(5000);
  if (e.peso <> 0) then
  begin
    e.dniEmisor:= random(30000) + 1;
    e.dniReceptor:= random(30000) + 1;
    e.ciudad:= CiudadAlAzar;
  end;
end;

{ ABB por ciudad: si existe suma el peso y 1; si no, la crea con esta encomienda }
procedure InsertarArbol (var a: arbol; e: encomienda);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.ciudad:= e.ciudad;
    a^.dato.sumaPesos:= e.peso;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.ciudad = a^.dato.ciudad) then
  begin
    a^.dato.sumaPesos:= a^.dato.sumaPesos + e.peso;
    a^.dato.cant:= a^.dato.cant + 1;
  end
  else if (e.ciudad < a^.dato.ciudad) then
    InsertarArbol(a^.HI, e)
  else
    InsertarArbol(a^.HD, e);
end;

{ Inserta en la lista manteniendo el orden ascendente por suma de pesos }
procedure InsertarOrdenado (var L: lista; ic: infoCiudad);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= ic;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.sumaPesos < ic.sumaPesos) do
  begin
    ant:= act;
    act:= act^.sig;
  end;
  if (ant = nil) then
    L:= nuevo
  else
    ant^.sig:= nuevo;
  nuevo^.sig:= act;
end;

{ Recorrido COMPLETO: ciudades con cant > x, insertadas ordenadas por suma }
procedure RecorrerMayores (a: arbol; x: integer; var L: lista);
begin
  if (a <> nil) then
  begin
    if (a^.dato.cant > x) then
      InsertarOrdenado(L, a^.dato);
    RecorrerMayores(a^.HI, x, L);
    RecorrerMayores(a^.HD, x, L);
  end;
end;

{ Busca una ciudad bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; n: string): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (n = a^.dato.ciudad) then
    Buscar:= a
  else if (n < a^.dato.ciudad) then
    Buscar:= Buscar(a^.HI, n)
  else
    Buscar:= Buscar(a^.HD, n);
end;

procedure InformarCiudad (ic: infoCiudad);
begin
  writeln('  ', ic.ciudad, ': ', ic.cant, ' encomiendas - ', ic.sumaPesos:0:0, ' gramos');
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguna');
  while (L <> nil) do
  begin
    InformarCiudad(L^.dato);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarEncomiendas (var a: arbol);
var
  e: encomienda;
begin
  a:= nil;
  leerEncomienda(e);
  while (e.peso <> 0) do
  begin
    InsertarArbol(a, e);
    leerEncomienda(e);
  end;
end;

{ Inciso b }
procedure CiudadesMasDeX (a: arbol; x: integer; var L: lista);
begin
  L:= nil;
  RecorrerMayores(a, x, L);
end;

{ Inciso c: devuelve la informacion de la ciudad n y si existe }
procedure InfoDeCiudad (a: arbol; n: string; var ic: infoCiudad; var existe: boolean);
var
  nodo: arbol;
begin
  nodo:= Buscar(a, n);
  if (nodo = nil) then
    existe:= false
  else
  begin
    ic:= nodo^.dato;
    existe:= true;
  end;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  x: integer;
  n: string;
  ic: infoCiudad;
  existe: boolean;
begin
  randomize;

  CargarEncomiendas(a);                                       { a }

  write('Ingrese un valor X: ');
  readln(x);
  CiudadesMasDeX(a, x, L);                                    { b }
  writeln('Ciudades con mas de ', x, ' encomiendas (por suma de pesos):');
  InformarLista(L);

  write('Ingrese el nombre de una ciudad: ');
  readln(n);
  InfoDeCiudad(a, n, ic, existe);                             { c }
  if existe then
    InformarCiudad(ic)
  else
    writeln('La ciudad ', n, ' no existe');
end.