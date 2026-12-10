program ApellidoNombre;

{ P04 - Correo Argentino - envios agosto 2023
  Turno D - Tema 1 - 12/09/2023

  El Correo Argentino necesita procesar los envíos entregados durante el mes de Agosto
  de 2023. De cada envío se conoce el código del cliente, día, código postal y peso del
  paquete.
  a)  Implementar un módulo que lea envíos, genere y retorne una estructura adecuada
  para la búsqueda por código postal, donde para cada código postal se almacenen
  juntos todos los envíos (código de cliente, día y peso del paquete). La lectura
  finaliza con peso de paquete 0. Se sugiere utilizar el módulo leerEnvio().
  b)  Implementar un módulo que reciba la estructura generada en a) y un código
  postal, y retorne todos los envíos de dicho código postal.
  c)  Realizar un módulo recursivo que reciba la estructura que retorna el inciso b) y
  retorne los dos códigos de cliente correspondientes al envío con mayor y menor
  peso. }

{ DECISIONES:
  a) "Adecuada para la busqueda por codigo postal" -> ABB por CP.
     "Para cada CP, juntos todos los envios" -> arbol de listas: UN nodo por
     CP y la lista de sus envios. En la lista va lo que pide: cliente, dia y
     peso (sin el CP, que ya esta en el nodo).
     El corte es peso = 0 (peso es real): se lee primero.
  b) El CP ES la clave -> se busca por un solo camino. "Retorne todos los
     envios" -> se devuelve la LISTA de ese nodo (si el CP no existe, nil).
  c) RECURSIVO sobre la LISTA de b). En UNA sola pasada se actualizan el
     maximo y el minimo de peso. Devuelve dos codigos de cliente -> se usan
     parametros var (peso max, peso min, cliente max, cliente min). }

type
  { Lo que se lee }
  envioLeido = record
                 cliente: integer;
                 dia: integer;
                 cp: integer;
                 peso: real;
               end;

  { Lo que se guarda en la lista }
  envio = record
            cliente: integer;
            dia: integer;
            peso: real;
          end;

  lista = ^nodoLista;
  nodoLista = record
                dato: envio;
                sig: lista;
              end;

  infoCP = record
             cp: integer;
             envios: lista;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCP;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un envio al azar. Primero el peso, que es el corte. }
procedure leerEnvio (var e: envioLeido);
begin
  e.peso:= random(3000) / 100;                 { 0.00 .. 29.99: puede salir el 0 }
  if (e.peso <> 0) then
  begin
    e.cliente:= random(100) + 1;
    e.dia:= random(31) + 1;
    e.cp:= random(30) + 1900;                  { rango chico para que se repitan }
  end;
end;

procedure AgregarAdelante (var L: lista; e: envio);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= e;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol de listas por CP: si el CP existe, agrega el envio a su lista;
  si no existe, crea el nodo con la lista vacia y le agrega el envio }
procedure InsertarArbol (var a: arbol; cp: integer; e: envio);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.cp:= cp;
    a^.dato.envios:= nil;
    AgregarAdelante(a^.dato.envios, e);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (cp = a^.dato.cp) then
    AgregarAdelante(a^.dato.envios, e)
  else if (cp < a^.dato.cp) then
    InsertarArbol(a^.HI, cp, e)
  else
    InsertarArbol(a^.HD, cp, e);
end;

{ Busca un CP bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; cp: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (cp = a^.dato.cp) then
    Buscar:= a
  else if (cp < a^.dato.cp) then
    Buscar:= Buscar(a^.HI, cp)
  else
    Buscar:= Buscar(a^.HD, cp);
end;

{ RECURSIVO sobre la lista: actualiza en una sola pasada el maximo y el
  minimo de peso, con sus codigos de cliente }
procedure MaxMinRecursivo (L: lista; var pesoMax, pesoMin: real;
                           var cliMax, cliMin: integer);
begin
  if (L <> nil) then
  begin
    if (L^.dato.peso > pesoMax) then
    begin
      pesoMax:= L^.dato.peso;
      cliMax:= L^.dato.cliente;
    end;
    if (L^.dato.peso < pesoMin) then
    begin
      pesoMin:= L^.dato.peso;
      cliMin:= L^.dato.cliente;
    end;
    MaxMinRecursivo(L^.sig, pesoMax, pesoMin, cliMax, cliMin);
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  Cliente ', L^.dato.cliente, ' - dia ', L^.dato.dia,
            ' - peso ', L^.dato.peso:0:2);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarEnvios (var a: arbol);
var
  el: envioLeido;
  e: envio;
begin
  a:= nil;
  leerEnvio(el);
  while (el.peso <> 0) do
  begin
    e.cliente:= el.cliente;
    e.dia:= el.dia;
    e.peso:= el.peso;
    InsertarArbol(a, el.cp, e);
    leerEnvio(el);
  end;
end;

{ Inciso b }
function EnviosDeCP (a: arbol; cp: integer): lista;
var
  nodo: arbol;
begin
  nodo:= Buscar(a, cp);
  if (nodo = nil) then
    EnviosDeCP:= nil
  else
    EnviosDeCP:= nodo^.dato.envios;
end;

{ Inciso c }
procedure ClientesMaxMin (L: lista; var cliMax, cliMin: integer);
var
  pesoMax, pesoMin: real;
begin
  pesoMax:= -1;
  pesoMin:= 9999;
  cliMax:= 0;
  cliMin:= 0;
  MaxMinRecursivo(L, pesoMax, pesoMin, cliMax, cliMin);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  cp, cliMax, cliMin: integer;
begin
  randomize;

  CargarEnvios(a);                                            { a }

  write('Ingrese un codigo postal: ');
  readln(cp);
  L:= EnviosDeCP(a, cp);                                      { b }
  writeln('Envios del codigo postal ', cp, ':');
  InformarLista(L);

  ClientesMaxMin(L, cliMax, cliMin);                          { c }
  if (L = nil) then
    writeln('No hay envios para ese codigo postal')
  else
  begin
    writeln('Cliente del envio de mayor peso: ', cliMax);
    writeln('Cliente del envio de menor peso: ', cliMin);
  end;
end.