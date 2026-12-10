program ApellidoNombre;

{ P05 - Aerolineas Argentinas - pasajes 2023
  Turno D - Tema 2 - 12/09/2023

  Aerolíneas Argentinas necesita procesar los pasajes vendidos durante 2023. De cada
  pasaje se conoce el código de vuelo, código del cliente, código ciudad destino y monto
  del pasaje.
  a)  Implementar un módulo que lea pasajes, genere y retorne una estructura
  adecuada para la búsqueda por código de ciudad destino, donde para cada código
  de ciudad destino se almacenan juntos todos los pasajes (código de vuelo, código
  de cliente y monto del pasaje). La lectura finaliza con el monto de pasaje 0. Se
  sugiere utilizar el módulo leerPasaje().
  b)  Implementar un módulo que reciba la estructura generada en a) y un código de
  ciudad destino y retorne todos los pasajes hacia esa ciudad destino.
  c)  Realizar un módulo que reciba la estructura generada en a) y retorne el código de
  ciudad de destino con mayor cantidad de pasajes vendidos. }

{ DECISIONES:
  a) "Adecuada para la busqueda por ciudad destino" -> ABB por ciudad.
     "Para cada ciudad, juntos todos los pasajes" -> arbol de listas: UN nodo
     por ciudad y la lista de sus pasajes. En la lista va lo que pide: vuelo,
     cliente y monto (sin la ciudad, que ya esta en el nodo).
     El corte es monto = 0 (monto es real): se lee primero.
  b) La ciudad ES la clave -> se busca por un solo camino. "Retorne todos los
     pasajes" -> se devuelve la LISTA de ese nodo (si no existe, nil).
  c) Recibe el ARBOL de a). La cantidad de pasajes de cada ciudad = cantidad de
     elementos de su lista. Se busca el maximo entre TODAS las ciudades ->
     recorrido COMPLETO del arbol, con el maximo en dos parametros var
     (cantidad y ciudad). Una funcion del inciso devuelve la ciudad. }

type
  { Lo que se lee }
  pasajeLeido = record
                  vuelo: integer;
                  cliente: integer;
                  ciudad: integer;
                  monto: real;
                end;

  { Lo que se guarda en la lista }
  pasaje = record
             vuelo: integer;
             cliente: integer;
             monto: real;
           end;

  lista = ^nodoLista;
  nodoLista = record
                dato: pasaje;
                sig: lista;
              end;

  infoCiudad = record
                 ciudad: integer;
                 pasajes: lista;
               end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCiudad;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un pasaje al azar. Primero el monto, que es el corte. }
procedure leerPasaje (var p: pasajeLeido);
begin
  p.monto:= random(5000) / 10;                 { 0.0 .. 499.9: puede salir el 0 }
  if (p.monto <> 0) then
  begin
    p.vuelo:= random(200) + 1;
    p.cliente:= random(300) + 1;
    p.ciudad:= random(30) + 1;                 { rango chico para que se repitan }
  end;
end;

procedure AgregarAdelante (var L: lista; p: pasaje);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= p;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por ciudad: si existe, agrega el pasaje a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega el pasaje }
procedure InsertarArbol (var a: arbol; ciudad: integer; p: pasaje);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.ciudad:= ciudad;
    a^.dato.pasajes:= nil;
    AgregarAdelante(a^.dato.pasajes, p);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (ciudad = a^.dato.ciudad) then
    AgregarAdelante(a^.dato.pasajes, p)
  else if (ciudad < a^.dato.ciudad) then
    InsertarArbol(a^.HI, ciudad, p)
  else
    InsertarArbol(a^.HD, ciudad, p);
end;

{ Busca una ciudad bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; ciudad: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (ciudad = a^.dato.ciudad) then
    Buscar:= a
  else if (ciudad < a^.dato.ciudad) then
    Buscar:= Buscar(a^.HI, ciudad)
  else
    Buscar:= Buscar(a^.HD, ciudad);
end;

{ Cantidad de elementos de una lista }
function ContarLista (L: lista): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarLista:= cant;
end;

{ Recorrido COMPLETO: actualiza la ciudad con mas pasajes }
procedure MaximoArbol (a: arbol; var maxCant, maxCiudad: integer);
var
  cant: integer;
begin
  if (a <> nil) then
  begin
    MaximoArbol(a^.HI, maxCant, maxCiudad);
    cant:= ContarLista(a^.dato.pasajes);
    if (cant > maxCant) then
    begin
      maxCant:= cant;
      maxCiudad:= a^.dato.ciudad;
    end;
    MaximoArbol(a^.HD, maxCant, maxCiudad);
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  Vuelo ', L^.dato.vuelo, ' - cliente ', L^.dato.cliente,
            ' - $', L^.dato.monto:0:2);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarPasajes (var a: arbol);
var
  pl: pasajeLeido;
  p: pasaje;
begin
  a:= nil;
  leerPasaje(pl);
  while (pl.monto <> 0) do
  begin
    p.vuelo:= pl.vuelo;
    p.cliente:= pl.cliente;
    p.monto:= pl.monto;
    InsertarArbol(a, pl.ciudad, p);
    leerPasaje(pl);
  end;
end;

{ Inciso b }
function PasajesDeCiudad (a: arbol; ciudad: integer): lista;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, ciudad);
  if (nodo = nil) then
    PasajesDeCiudad:= nil
  else
    PasajesDeCiudad:= nodo^.dato.pasajes;
end;

{ Inciso c }
function CiudadMasPasajes (a: arbol): integer;
var
  maxCant, maxCiudad: integer;
begin
  maxCant:= -1;
  maxCiudad:= 0;
  MaximoArbol(a, maxCant, maxCiudad);
  CiudadMasPasajes:= maxCiudad;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  ciudad: integer;
begin
  randomize;

  CargarPasajes(a);                                           { a }

  write('Ingrese un codigo de ciudad destino: ');
  readln(ciudad);
  writeln('Pasajes hacia la ciudad ', ciudad, ':');
  InformarLista(PasajesDeCiudad(a, ciudad));                  { b }

  writeln('Ciudad destino con mas pasajes: ', CiudadMasPasajes(a));   { c }
end.