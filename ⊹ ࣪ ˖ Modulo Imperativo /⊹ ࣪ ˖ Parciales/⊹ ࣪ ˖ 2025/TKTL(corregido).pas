program ApellidoNombre;

{ P45 - Empresa "Rapidisima" 
  Turno K/L - 19/09/2025

  La empresa "Rapidísima" necesita procesar los envíos entregados durante 2024. De
  cada envío se conoce el código del cliente, mes, código postal de destino.
  a)  Implementar un módulo que lea envíos, genere y retorne un árbol binario de
  búsqueda ordenado por código postal, donde para cada código postal se
  almacenan los paquetes organizados por mes. La lectura finaliza con código de
  cliente 0. Se sugiere utilizar el módulo leerEnvio().
  b)  Implementar un módulo que reciba la estructura generada en a), un código postal
  y un valor entero, y retorne la cantidad de meses cuya cantidad de envíos sea
  igual al valor ingresado.
  c)  Realizar un módulo que reciba la estructura generada en a), dos códigos postales y
  retorne una estructura con los códigos postales (entre los dos códigos ingresados,
  sin incluirlos) con al menos 1 mes sin envíos. }

{ DECISIONES:
  a) ABB por codigo postal, con UN nodo por codigo postal. "Organizados por mes"
     (1..12) -> dentro de cada nodo, un vector [1..12] de listas: en la posicion
     m estan los paquetes de ese mes. Al CREAR el nodo se ponen las 12 listas
     en nil.
  b) El codigo postal ES la clave: se busca por un solo camino. Despues, para
     cada mes se cuenta su lista y se compara con el valor.
     Si el codigo postal no existe, la cantidad es 0.
  c) Rango de la clave SIN incluir los extremos -> poda con <= y >=.
     Un codigo postal tiene un mes sin envios si alguna de sus 12 listas
     esta vacia. El resultado es una lista de codigos postales; con el
     recorrido HD - nodo - HI y agregar adelante queda ordenada de menor a mayor. }

type
  rangoMes = 1..12;

  envio = record
            cliente: integer;
            mes: rangoMes;
            cp: integer;
          end;

  lista = ^nodoLista;
  nodoLista = record
                dato: envio;
                sig: lista;
              end;

  vectorMeses = array [rangoMes] of lista;

  infoCP = record
             cp: integer;
             meses: vectorMeses;
           end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoCP;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso c) }
  listaCP = ^nodoCP;
  nodoCP = record
             cp: integer;
             sig: listaCP;
           end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un envio al azar. Primero el cliente, que es el corte. }
procedure leerEnvio (var e: envio);
begin
  e.cliente:= random(100);                     { 0..99: puede salir el 0 }
  if (e.cliente <> 0) then
  begin
    e.mes:= random(12) + 1;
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

procedure AgregarAdelanteCP (var L: listaCP; cp: integer);
var
  nuevo: listaCP;
begin
  new(nuevo);
  nuevo^.cp:= cp;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Arbol por codigo postal: si el CP existe, agrega el envio a la lista de su
  mes; si no existe, crea el nodo con las 12 listas vacias }
procedure InsertarArbol (var a: arbol; e: envio);
var
  m: rangoMes;
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.cp:= e.cp;
    for m:= 1 to 12 do
      a^.dato.meses[m]:= nil;                  { inicializar al CREAR el nodo }
    AgregarAdelante(a^.dato.meses[e.mes], e);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.cp = a^.dato.cp) then
    AgregarAdelante(a^.dato.meses[e.mes], e)
  else if (e.cp < a^.dato.cp) then
    InsertarArbol(a^.HI, e)
  else
    InsertarArbol(a^.HD, e);
end;

{ Busca un codigo postal bajando por un solo camino. Devuelve nil si no existe. }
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

{ Devuelve la cantidad de elementos de una lista }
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

{ Devuelve true si alguno de los 12 meses no tiene envios (lista vacia) }
function TieneMesVacio (v: vectorMeses): boolean;
var
  m: integer;
begin
  m:= 1;
  while (m <= 12) and (v[m] <> nil) do        { corta apenas encuentra uno vacio }
    m:= m + 1;
  TieneMesVacio:= (m <= 12);
end;

{ Rango de CP SIN incluir extremos, con poda. Orden HD - nodo - HI con agregar
  adelante: la lista queda ordenada de menor a mayor. }
procedure RecorrerRango (a: arbol; cp1, cp2: integer; var res: listaCP);
begin
  if (a <> nil) then
  begin
    if (a^.dato.cp <= cp1) then
      RecorrerRango(a^.HD, cp1, cp2, res)               { muy chico (o igual): solo derecha }
    else if (a^.dato.cp >= cp2) then
      RecorrerRango(a^.HI, cp1, cp2, res)               { muy grande (o igual): solo izquierda }
    else
    begin
      RecorrerRango(a^.HD, cp1, cp2, res);
      if TieneMesVacio(a^.dato.meses) then
        AgregarAdelanteCP(res, a^.dato.cp);
      RecorrerRango(a^.HI, cp1, cp2, res);
    end;
  end;
end;

procedure InformarListaCP (L: listaCP);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  CP ', L^.cp);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarEnvios (var a: arbol);
var
  e: envio;
begin
  a:= nil;
  leerEnvio(e);
  while (e.cliente <> 0) do
  begin
    InsertarArbol(a, e);
    leerEnvio(e);
  end;
end;

{ Inciso b }
function MesesConCantidad (a: arbol; cp, valor: integer): integer;
var
  nodo: arbol;
  m: rangoMes;
  cant: integer;
begin
  cant:= 0;
  nodo:= Buscar(a, cp);
  if (nodo <> nil) then
    for m:= 1 to 12 do
      if (ContarLista(nodo^.dato.meses[m]) = valor) then
        cant:= cant + 1;
  MesesConCantidad:= cant;
end;

{ Inciso c }
procedure CPConMesVacio (a: arbol; cp1, cp2: integer; var res: listaCP);
begin
  res:= nil;
  RecorrerRango(a, cp1, cp2, res);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  res: listaCP;
  cp, valor, cp1, cp2, aux: integer;
begin
  randomize;

  CargarEnvios(a);                                            { a }

  write('Ingrese un codigo postal: ');
  readln(cp);
  write('Ingrese la cantidad de envios a buscar: ');
  readln(valor);
  writeln('Meses con exactamente ', valor, ' envios: ',
          MesesConCantidad(a, cp, valor));                    { b }

  write('Ingrese el primer codigo postal: ');
  readln(cp1);
  write('Ingrese el segundo codigo postal: ');
  readln(cp2);
  if (cp1 > cp2) then
  begin
    aux:= cp1;
    cp1:= cp2;
    cp2:= aux;
  end;
  CPConMesVacio(a, cp1, cp2, res);                            { c }
  writeln('Codigos postales entre ', cp1, ' y ', cp2, ' con algun mes sin envios:');
  InformarListaCP(res);
end.