program ApellidoNombre;

{ Adicionales - Ejercicio 2 - Agencia de autos

  2) Una agencia dedicada a la venta de autos ha organizado su stock y, tiene la información de
  los autos en venta. Implementar un programa que:
  a) Genere la información de los autos (patente, año de fabricación (2015..2026), marca,
  color y modelo, finalizando con marca ‘MMM’) y los almacene en dos estructuras de
  datos:
  i) Una estructura eficiente para la búsqueda por patente.
  ii) Una estructura eficiente para la búsqueda por marca.
  b) Invoque un módulo que reciba la estructura generada en el inciso a) i) y una marca y
  retorne la cantidad de autos de dicha marca que posee la agencia.
  c) Invoque a un módulo que reciba la estructura generada en el inciso a) ii) y una marca y
  retorne la cantidad de autos de dicha marca que posee la agencia.
  d) Invoque a un módulo que reciba el árbol generado en el inciso a) i) y retorne una
  estructura con la información de los autos agrupados por año de fabricación.
  e) Invoque a un módulo que reciba el árbol generado en el inciso a) i) y una patente y
  devuelva el modelo del auto con dicha patente.
  f) Invoque a un módulo que reciba el árbol generado en el inciso a) ii) y una patente y
  devuelva el color del auto con dicha patente. }

{ DECISIONES:
  Patente, marca, color y modelo son TEXTO -> string (el enunciado los da como
  texto y la marca de corte es 'MMM').
  a) UN solo modulo que genera y arma las DOS estructuras (dos parametros var).
     i.  ABB por patente con UN auto por nodo (la patente no se repite).
     ii. ABB por marca: cada marca aparece muchas veces -> arbol de listas,
         UN nodo por marca y la lista de sus autos (sin la marca, para no
         repetir informacion).
     El corte es marca = 'MMM': se genera primero.
  b) En i) la marca NO es la clave -> recorrido COMPLETO.
  c) En ii) la marca ES la clave -> buscar por un solo camino y contar la lista.
  d) "Agrupados por anio" (2015..2026) -> vector [2015..2026] de listas de
     autos, en nil. Se recorre TODO el arbol i).
  e) En i) la patente ES la clave -> buscar por un solo camino; si no existe
     se devuelve '' (texto vacio).
  f) En ii) la patente NO es la clave -> recorrido de arbol y listas hasta
     encontrarla (se corta al encontrarla); si no existe se devuelve ''. }

type
  rangoAnio = 2015..2026;

  auto = record
           patente: string;
           anio: rangoAnio;
           marca: string;
           color: string;
           modelo: string;
         end;

  { Estructura i) }
  arbolPat = ^nodoPat;
  nodoPat = record
              dato: auto;
              HI: arbolPat;
              HD: arbolPat;
            end;

  { Estructura ii): lo que va en la lista (sin la marca) }
  autoSinMarca = record
                   patente: string;
                   anio: rangoAnio;
                   color: string;
                   modelo: string;
                 end;

  listaMarca = ^nodoLM;
  nodoLM = record
             dato: autoSinMarca;
             sig: listaMarca;
           end;

  infoMarca = record
                marca: string;
                autos: listaMarca;
              end;

  arbolMarca = ^nodoMarca;
  nodoMarca = record
                dato: infoMarca;
                HI: arbolMarca;
                HD: arbolMarca;
              end;

  { Estructura de d) }
  listaAutos = ^nodoAuto;
  nodoAuto = record
               dato: auto;
               sig: listaAutos;
             end;

  vectorAnios = array [rangoAnio] of listaAutos;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function MarcaAlAzar: string;
begin
  case random(6) of
    0: MarcaAlAzar:= 'MMM';                    { corte }
    1: MarcaAlAzar:= 'Ford';
    2: MarcaAlAzar:= 'Fiat';
    3: MarcaAlAzar:= 'Toyota';
    4: MarcaAlAzar:= 'Renault';
    5: MarcaAlAzar:= 'Peugeot';
  end;
end;

function ColorAlAzar: string;
begin
  case random(4) of
    0: ColorAlAzar:= 'Blanco';
    1: ColorAlAzar:= 'Negro';
    2: ColorAlAzar:= 'Gris';
    3: ColorAlAzar:= 'Rojo';
  end;
end;

{ Patente al azar de 3 letras y 3 numeros, por ejemplo ABC123 }
function PatenteAlAzar: string;
var
  p: string;
  i: integer;
begin
  p:= '';
  for i:= 1 to 3 do
    p:= p + chr(ord('A') + random(26));
  for i:= 1 to 3 do
    p:= p + chr(ord('0') + random(10));
  PatenteAlAzar:= p;
end;

{ Genera un auto al azar. Primero la marca, que es el corte. }
procedure leerAuto (var au: auto);
begin
  au.marca:= MarcaAlAzar;
  if (au.marca <> 'MMM') then
  begin
    au.patente:= PatenteAlAzar;
    au.anio:= random(12) + 2015;               { 2015..2026 }
    au.color:= ColorAlAzar;
    au.modelo:= 'Modelo' + chr(ord('A') + random(5));
  end;
end;

{ i) ABB por patente }
procedure InsertarPatente (var a: arbolPat; au: auto);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= au;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (au.patente < a^.dato.patente) then
    InsertarPatente(a^.HI, au)
  else
    InsertarPatente(a^.HD, au);
end;

procedure AgregarAdelanteLM (var L: listaMarca; d: autoSinMarca);
var
  nuevo: listaMarca;
begin
  new(nuevo);
  nuevo^.dato:= d;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ ii) Arbol de listas por marca }
procedure InsertarMarca (var a: arbolMarca; marca: string; d: autoSinMarca);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.marca:= marca;
    a^.dato.autos:= nil;
    AgregarAdelanteLM(a^.dato.autos, d);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (marca = a^.dato.marca) then
    AgregarAdelanteLM(a^.dato.autos, d)
  else if (marca < a^.dato.marca) then
    InsertarMarca(a^.HI, marca, d)
  else
    InsertarMarca(a^.HD, marca, d);
end;

procedure AgregarAdelanteAuto (var L: listaAutos; au: auto);
var
  nuevo: listaAutos;
begin
  new(nuevo);
  nuevo^.dato:= au;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Busca una marca bajando por un solo camino }
function BuscarMarca (a: arbolMarca; marca: string): arbolMarca;
begin
  if (a = nil) then
    BuscarMarca:= nil
  else if (marca = a^.dato.marca) then
    BuscarMarca:= a
  else if (marca < a^.dato.marca) then
    BuscarMarca:= BuscarMarca(a^.HI, marca)
  else
    BuscarMarca:= BuscarMarca(a^.HD, marca);
end;

function ContarLista (L: listaMarca): integer;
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

{ Recorrido COMPLETO de i) agregando cada auto a la lista de su anio }
procedure AgruparPorAnio (a: arbolPat; var v: vectorAnios);
begin
  if (a <> nil) then
  begin
    AgruparPorAnio(a^.HI, v);
    AgregarAdelanteAuto(v[a^.dato.anio], a^.dato);
    AgruparPorAnio(a^.HD, v);
  end;
end;

{ Busca la patente en una lista; si la encuentra deja el color en "color" }
procedure BuscarEnLista (L: listaMarca; pat: string; var encontre: boolean;
                         var color: string);
begin
  while (L <> nil) and (not encontre) do
  begin
    if (L^.dato.patente = pat) then
    begin
      encontre:= true;
      color:= L^.dato.color;
    end;
    L:= L^.sig;
  end;
end;

{ Recorre el arbol ii) y sus listas hasta encontrar la patente }
procedure BuscarPatenteEnMarcas (a: arbolMarca; pat: string; var encontre: boolean;
                                 var color: string);
begin
  if (a <> nil) and (not encontre) then
  begin
    BuscarEnLista(a^.dato.autos, pat, encontre, color);
    BuscarPatenteEnMarcas(a^.HI, pat, encontre, color);
    BuscarPatenteEnMarcas(a^.HD, pat, encontre, color);
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarAutos (var aPat: arbolPat; var aMarca: arbolMarca);
var
  au: auto;
  d: autoSinMarca;
begin
  aPat:= nil;
  aMarca:= nil;
  leerAuto(au);
  while (au.marca <> 'MMM') do
  begin
    InsertarPatente(aPat, au);                               { i }
    d.patente:= au.patente;
    d.anio:= au.anio;
    d.color:= au.color;
    d.modelo:= au.modelo;
    InsertarMarca(aMarca, au.marca, d);                      { ii }
    leerAuto(au);
  end;
end;

{ Inciso b: en i) la marca no es la clave -> recorrido completo }
function CantMarcaEnPatentes (a: arbolPat; marca: string): integer;
begin
  if (a = nil) then
    CantMarcaEnPatentes:= 0
  else if (a^.dato.marca = marca) then
    CantMarcaEnPatentes:= 1 + CantMarcaEnPatentes(a^.HI, marca)
                          + CantMarcaEnPatentes(a^.HD, marca)
  else
    CantMarcaEnPatentes:= CantMarcaEnPatentes(a^.HI, marca)
                          + CantMarcaEnPatentes(a^.HD, marca);
end;

{ Inciso c: en ii) la marca es la clave -> buscar y contar }
function CantMarcaEnMarcas (a: arbolMarca; marca: string): integer;
var
  nodo: arbolMarca;
begin
  nodo:= BuscarMarca(a, marca);
  if (nodo = nil) then
    CantMarcaEnMarcas:= 0
  else
    CantMarcaEnMarcas:= ContarLista(nodo^.dato.autos);
end;

{ Inciso d }
procedure AutosPorAnio (a: arbolPat; var v: vectorAnios);
var
  an: rangoAnio;
begin
  for an:= 2015 to 2026 do
    v[an]:= nil;
  AgruparPorAnio(a, v);
end;

{ Inciso e: en i) la patente es la clave -> un solo camino }
function ModeloDePatente (a: arbolPat; pat: string): string;
begin
  if (a = nil) then
    ModeloDePatente:= ''                       { no existe }
  else if (pat = a^.dato.patente) then
    ModeloDePatente:= a^.dato.modelo
  else if (pat < a^.dato.patente) then
    ModeloDePatente:= ModeloDePatente(a^.HI, pat)
  else
    ModeloDePatente:= ModeloDePatente(a^.HD, pat);
end;

{ Inciso f: en ii) la patente no es la clave -> recorrido hasta encontrarla }
function ColorDePatente (a: arbolMarca; pat: string): string;
var
  encontre: boolean;
  color: string;
begin
  encontre:= false;
  color:= '';
  BuscarPatenteEnMarcas(a, pat, encontre, color);
  ColorDePatente:= color;
end;

procedure InformarAnios (v: vectorAnios);
var
  an: rangoAnio;
  L: listaAutos;
begin
  for an:= 2015 to 2026 do
  begin
    write('  ', an, ':');
    L:= v[an];
    while (L <> nil) do
    begin
      write(' ', L^.dato.patente);
      L:= L^.sig;
    end;
    writeln;
  end;
end;


{ ==================== Programa principal ==================== }
var
  aPat: arbolPat;
  aMarca: arbolMarca;
  v: vectorAnios;
  marca, pat, res: string;
begin
  randomize;

  CargarAutos(aPat, aMarca);                                  { a }

  write('Ingrese una marca: ');
  readln(marca);
  writeln('Autos de la marca (i): ', CantMarcaEnPatentes(aPat, marca));   { b }
  writeln('Autos de la marca (ii): ', CantMarcaEnMarcas(aMarca, marca));  { c }

  AutosPorAnio(aPat, v);                                      { d }
  writeln('Patentes por anio:');
  InformarAnios(v);

  write('Ingrese una patente: ');
  readln(pat);
  res:= ModeloDePatente(aPat, pat);                           { e }
  if (res = '') then
    writeln('No se encontro la patente')
  else
    writeln('Modelo: ', res);
  res:= ColorDePatente(aMarca, pat);                          { f }
  if (res = '') then
    writeln('No se encontro la patente')
  else
    writeln('Color: ', res);
end.