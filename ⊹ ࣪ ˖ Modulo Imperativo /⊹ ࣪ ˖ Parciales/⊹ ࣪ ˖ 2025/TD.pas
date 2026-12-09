program ApellidoNombre;

{ P39 - Latam - pasajes agosto 2025
  Turno D - 17/09/2025

  Latam necesita procesar los pasajes vendidos en agosto de 2025. De cada pasaje se
  conoce el código de vuelo, día, dni del cliente, código ciudad destino y monto del
  pasaje.
  a)  Implementar un módulo que lea pasajes, genere y retorne un árbol binario de
  búsqueda por código de ciudad destino y que almacene una lista con los pasajes
  (código de vuelo, dni del cliente y monto del pasaje) correspondientes. La lectura
  finaliza con dni 0. Se sugiere utilizar el módulo leerPasaje().
  b)  Implementar un módulo que reciba la estructura generada en a), dos códigos y un
  valor entero. El módulo debe retornar la cantidad de vuelos que realizó el cliente
  con DNI igual al valor ingresado cuyo código de destino está entre los dos códigos
  ingresados (no incluirlos).
  c)  Realizar un módulo que reciba la estructura generada en a). El módulo debe
  retornar el monto total acumulado en cada día del mes. }

{ DECISIONES:
  a) ABB por codigo de ciudad destino, con UN nodo por ciudad y la lista de
     sus pasajes (arbol de listas). El corte es dni = 0: se lee primero.
     ACLARACION: el enunciado dice que la lista guarda vuelo, dni y monto, pero
     el inciso c) necesita el DIA y recibe solo la estructura de a). Sin el dia
     el inciso c) es imposible, por eso el pasaje guardado tambien lleva el dia.
  b) La ciudad destino ES la clave y el rango NO incluye los extremos
     -> poda con <= y >=. El dni NO es la clave: en cada ciudad del rango se
     recorre su lista entera contando los pasajes de ese dni.
  c) El dia NO es la clave -> recorrido COMPLETO del arbol y de cada lista.
     "Monto acumulado en cada dia" -> vector acumulador [1..31] de reales
     (agosto tiene 31 dias), en 0 antes de recorrer. }

type
  rangoDia = 1..31;

  { Lo que se lee }
  pasajeLeido = record
                  vuelo: integer;
                  dia: rangoDia;
                  dni: integer;
                  ciudad: integer;
                  monto: real;
                end;

  { Lo que se guarda en la lista (sin la ciudad, que ya esta en el nodo) }
  pasaje = record
             vuelo: integer;
             dni: integer;
             monto: real;
             dia: rangoDia;              { necesario para el inciso c) }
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

  { Estructura del inciso c) }
  vectorDias = array [rangoDia] of real;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un pasaje al azar. Primero el dni, que es el corte. }
procedure leerPasaje (var p: pasajeLeido);
begin
  p.dni:= random(300);                         { 0..299: puede salir el 0 }
  if (p.dni <> 0) then
  begin
    p.vuelo:= random(100) + 1;
    p.dia:= random(31) + 1;
    p.ciudad:= random(20) + 1;                 { rango chico para que se repitan }
    p.monto:= random(100000) / 100 + 1000;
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

{ Arbol de listas por ciudad: si la ciudad existe, agrega el pasaje a su lista;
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

{ Cuenta los pasajes de un dni recorriendo TODA la lista }
function ContarDni (L: lista; dni: integer): integer;
var
  cant: integer;
begin
  cant:= 0;
  while (L <> nil) do
  begin
    if (L^.dato.dni = dni) then
      cant:= cant + 1;
    L:= L^.sig;
  end;
  ContarDni:= cant;
end;

{ Ciudades entre c1 y c2 SIN incluirlas, con poda; suma los pasajes del dni }
function ContarEnRango (a: arbol; c1, c2, dni: integer): integer;
begin
  if (a = nil) then
    ContarEnRango:= 0
  else if (a^.dato.ciudad <= c1) then
    ContarEnRango:= ContarEnRango(a^.HD, c1, c2, dni)        { muy chica (o igual): solo derecha }
  else if (a^.dato.ciudad >= c2) then
    ContarEnRango:= ContarEnRango(a^.HI, c1, c2, dni)        { muy grande (o igual): solo izquierda }
  else
    ContarEnRango:= ContarDni(a^.dato.pasajes, dni)
                    + ContarEnRango(a^.HI, c1, c2, dni)
                    + ContarEnRango(a^.HD, c1, c2, dni);
end;

procedure InicializarVector (var v: vectorDias);
var
  d: rangoDia;
begin
  for d:= 1 to 31 do
    v[d]:= 0;
end;

{ Suma el monto de cada pasaje de la lista en la posicion de su dia }
procedure AcumularLista (L: lista; var v: vectorDias);
begin
  while (L <> nil) do
  begin
    v[L^.dato.dia]:= v[L^.dato.dia] + L^.dato.monto;
    L:= L^.sig;
  end;
end;

{ Recorrido COMPLETO del arbol (el dia no es la clave) }
procedure AcumularArbol (a: arbol; var v: vectorDias);
begin
  if (a <> nil) then
  begin
    AcumularArbol(a^.HI, v);
    AcumularLista(a^.dato.pasajes, v);
    AcumularArbol(a^.HD, v);
  end;
end;

procedure InformarVector (v: vectorDias);
var
  d: rangoDia;
begin
  for d:= 1 to 31 do
    writeln('  Dia ', d, ': $', v[d]:0:2);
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
  while (pl.dni <> 0) do
  begin
    p.vuelo:= pl.vuelo;
    p.dni:= pl.dni;
    p.monto:= pl.monto;
    p.dia:= pl.dia;
    InsertarArbol(a, pl.ciudad, p);
    leerPasaje(pl);
  end;
end;

{ Inciso b }
function VuelosDelCliente (a: arbol; c1, c2, dni: integer): integer;
begin
  VuelosDelCliente:= ContarEnRango(a, c1, c2, dni);
end;

{ Inciso c }
procedure MontoPorDia (a: arbol; var v: vectorDias);
begin
  InicializarVector(v);
  AcumularArbol(a, v);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorDias;
  c1, c2, aux, dni: integer;
begin
  randomize;

  CargarPasajes(a);                                           { a }

  write('Ingrese el primer codigo de ciudad: ');
  readln(c1);
  write('Ingrese el segundo codigo de ciudad: ');
  readln(c2);
  if (c1 > c2) then
  begin
    aux:= c1;
    c1:= c2;
    c2:= aux;
  end;
  write('Ingrese el dni del cliente: ');
  readln(dni);
  writeln('Vuelos del cliente ', dni, ' con destino entre ', c1, ' y ', c2,
          ' (sin incluirlos): ', VuelosDelCliente(a, c1, c2, dni));   { b }

  MontoPorDia(a, v);                                          { c }
  writeln('Monto acumulado por dia:');
  InformarVector(v);
end.