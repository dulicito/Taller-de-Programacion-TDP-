program ApellidoNombre; 

{ P37 - Correo Argentino por tipo de envio - RECUPERATORIO
  Recuperatorio (redictado) - Tema 1 - 30/06/2025

  Correo Argentino desea analizar la información de los paquetes enviados durante
  2024. De cada paquete enviado se conoce: código de envío, tipo de envío (1..4), DNI
  del emisor, DNI del receptor y su peso en gramos. Realice un programa que contenga e
  invoque a:
  a.  Un módulo que lea la información de paquetes enviados y retorne una estructura
  que agrupe los paquetes enviados según el tipo de envío. Para cada tipo de envío,
  se requiere que la búsqueda por peso en gramos sea lo más eficiente posible. La
  lectura finaliza al leer un paquete con código de envío 0.
  b.  Un módulo que reciba la estructura generada en a) y un tipo de envío X, y retorne
  toda la información del paquete con mayor peso del tipo de envío X.
  c.  Un módulo que reciba la estructura generada en a), un tipo de envío X y un DNI D,
  y retorne la cantidad total de paquetes enviados por el emisor con DNI D, bajo el
  tipo de envío X. }

{ DECISIONES:
  a) "Agrupe segun el tipo de envio" (1..4) -> vector [1..4].
     "Busqueda por peso lo mas eficiente posible" -> en cada tipo, un ABB
     ordenado por peso. Un nodo por paquete; los pesos repetidos van a la derecha.
  b) El peso ES la clave del arbol: el paquete mas pesado es el nodo de mas a la
     derecha. Se baja solo por HD, y solo en el arbol del tipo X.
     Si ese arbol esta vacio, "hay" queda en false.
  c) El DNI del emisor NO es la clave: se recorre TODO el arbol, pero solo el
     del tipo X. }

type
  sub_tenvio = 1..4;

  paquete = record
              codEnvio: integer;
              tipoEnvio: sub_tenvio;
              DNIemisor: integer;
              DNIreceptor: integer;
              pesoGr: integer;
            end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: paquete;
                HI: arbol;
                HD: arbol;
              end;

  vectorTipos = array [sub_tenvio] of arbol;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Modulo provisto por la catedra }
procedure leerPaquete (var p: paquete);
begin
  p.codEnvio:= random(101);                    { 0..100: puede salir el 0 }
  if (p.codEnvio <> 0) then
  begin
    p.tipoEnvio:= 1 + random(4);
    p.DNIemisor:= 9 + random(50);
    p.DNIreceptor:= 6 + random(50);
    p.pesoGr:= 100 + random(1000);
  end;
end;

procedure InicializarVector (var v: vectorTipos);
var
  i: sub_tenvio;
begin
  for i:= 1 to 4 do
    v[i]:= nil;
end;

{ Inserta un paquete en un ABB ordenado por peso (repetidos a la derecha) }
procedure InsertarPorPeso (var a: arbol; p: paquete);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= p;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (p.pesoGr < a^.dato.pesoGr) then
    InsertarPorPeso(a^.HI, p)
  else
    InsertarPorPeso(a^.HD, p);
end;

{ Devuelve el nodo de mas a la derecha (el de mayor peso), o nil si esta vacio }
function MasALaDerecha (a: arbol): arbol;
begin
  if (a = nil) then
    MasALaDerecha:= nil
  else if (a^.HD = nil) then
    MasALaDerecha:= a
  else
    MasALaDerecha:= MasALaDerecha(a^.HD);
end;

{ Recorre TODO el arbol (el DNI no es la clave) y devuelve cuantos paquetes
  envio el emisor dni }
function ContarEmisor (a: arbol; dni: integer): integer;
begin
  if (a = nil) then
    ContarEmisor:= 0
  else if (a^.dato.DNIemisor = dni) then
    ContarEmisor:= 1 + ContarEmisor(a^.HI, dni) + ContarEmisor(a^.HD, dni)
  else
    ContarEmisor:= ContarEmisor(a^.HI, dni) + ContarEmisor(a^.HD, dni);
end;

procedure InformarPaquete (p: paquete);
begin
  writeln('  Codigo: ', p.codEnvio, '  Tipo: ', p.tipoEnvio, '  Emisor: ', p.DNIemisor,
          '  Receptor: ', p.DNIreceptor, '  Peso: ', p.pesoGr, ' g');
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarPaquetes (var v: vectorTipos);
var
  p: paquete;
begin
  InicializarVector(v);
  leerPaquete(p);
  while (p.codEnvio <> 0) do
  begin
    InsertarPorPeso(v[p.tipoEnvio], p);        { va al arbol de su tipo }
    leerPaquete(p);
  end;
end;

{ Inciso b }
procedure MayorPeso (v: vectorTipos; x: sub_tenvio; var hay: boolean; var paq: paquete);
var
  nodo: arbol;
begin
  nodo:= MasALaDerecha(v[x]);                  { solo el arbol del tipo X }