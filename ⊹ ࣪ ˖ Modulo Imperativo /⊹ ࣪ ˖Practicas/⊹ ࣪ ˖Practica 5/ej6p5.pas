program ApellidoNombre;

{ Adicionales - Ejercicio 6 - Empresa de logistica

  6) Una empresa de logística necesita implementar un programa para procesar los envíos
  realizados durante 2026. De cada envío se conoce el código del cliente, día, mes, código
  postal de destino y peso del paquete. En el programa se debe:
  a) Implementar un módulo que lea los envíos, genere y retorne un árbol binario de
  búsqueda ordenado por código postal, donde para cada código postal se almacenen la
  cantidad de paquetes enviados por mes. La lectura finaliza con código de cliente 0.
  b) Implementar un módulo que reciba la estructura generada en el inciso a), un código
  postal y un valor entero. El módulo debe retornar la cantidad de meses cuya cantidad
  supere al valor entero recibido para el código postal recibido.
  c) Implementar un módulo que reciba la estructura generada en el inciso a), dos códigos
  postales y retorne los códigos postales dentro de los dos códigos recibidos (incluirlos),
  que tuvieron al menos un mes sin envíos. }

{ DECISIONES:
  a) ABB por CP con UN nodo por CP. "La cantidad de paquetes por mes" ->
     dentro de cada nodo un vector CONTADOR [1..12] (no se guardan los envios).
     Al CREAR el nodo se ponen los 12 meses en 0; cada envio suma 1 en su mes.
     El corte es cliente = 0: se lee primero.
  b) El CP ES la clave -> se busca por un solo camino. Despues se cuentan los
     meses de su vector con cantidad > valor ("supere" = estrictamente mayor).
     Si el CP no existe, 0.
  c) El CP ES la clave y el rango INCLUYE los extremos -> poda con < y >.
     Un CP califica si alguno de sus 12 meses tiene 0. Se retorna una lista
     de CP; con el recorrido HD - nodo - HI y agregar adelante queda ordenada
     de menor a mayor. }

type
  rangoMes = 1..12;

  envio = record
            cliente: integer;
            dia: integer;
            mes: rangoMes;
            cp: integer;
            peso: real;
          end;

  vectorMeses = array [rangoMes] of integer;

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

  { Estructura de c) }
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
  e.cliente:= random(200);                     { 0..199: puede salir el 0 }
  if (e.cliente <> 0) then
  begin
    e.dia:= random(28) + 1;
    e.mes:= random(12) + 1;
    e.cp:= random(30) + 1900;                  { rango chico para que se repitan }
    e.peso:= random(3000) / 100 + 0.1;
  end;
end;

{ Arbol por CP con vector contador: si el CP existe suma 1 en su mes;
  si no, crea el nodo con los 12 meses en 0 y suma 1 }
procedure InsertarArbol (var a: arbol; e: envio);
var
  m: rangoMes;
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.cp:= e.cp;
    for m:= 1 to 12 do
      a^.dato.meses[m]:= 0;                    { inicializar al CREAR el nodo }
    a^.dato.meses[e.mes]:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (e.cp = a^.dato.cp) then
    a^.dato.meses[e.mes]:= a^.dato.meses[e.mes] + 1
  else if (e.cp < a^.dato.cp) then
    InsertarArbol(a^.HI, e)
  else
    InsertarArbol(a^.HD, e);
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

{ true si alguno de los 12 meses tiene 0 envios (corta al encontrarlo) }
function TieneMesVacio (v: vectorMeses): boolean;
var
  m: integer;
begin
  m:= 1;
  while (m <= 12) and (v[m] <> 0) do
    m:= m + 1;
  TieneMesVacio:= (m <= 12);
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

{ CP entre cp1 y cp2 (INCLUIDOS), con poda. HD - nodo - HI: lista ordenada }
procedure RecorrerRango (a: arbol; cp1, cp2: integer; var L: listaCP);
begin
  if (a <> nil) then
  begin
    if (a^.dato.cp < cp1) then
      RecorrerRango(a^.HD, cp1, cp2, L)                { muy chico: solo derecha }
    else if (a^.dato.cp > cp2) then
      RecorrerRango(a^.HI, cp1, cp2, L)                { muy grande: solo izquierda }
    else
    begin
      RecorrerRango(a^.HD, cp1, cp2, L);
      if TieneMesVacio(a^.dato.meses) then
        AgregarAdelanteCP(L, a^.dato.cp);
      RecorrerRango(a^.HI, cp1, cp2, L);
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
function MesesQueSuperan (a: arbol; cp, valor: integer): integer;
var
  nodo: arbol;
  m: rangoMes;
  cant: integer;
begin
  cant:= 0;
  nodo:= Buscar(a, cp);
  if (nodo <> nil) then
    for m:= 1 to 12 do
      if (nodo^.dato.meses[m] > valor) then
        cant:= cant + 1;
  MesesQueSuperan:= cant;
end;

{ Inciso c }
procedure CPConMesVacio (a: arbol; cp1, cp2: integer; var L: listaCP);
begin
  L:= nil;
  RecorrerRango(a, cp1, cp2, L);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: listaCP;
  cp, valor, cp1, cp2, aux: integer;
begin
  randomize;

  CargarEnvios(a);                                            { a }

  write('Ingrese un codigo postal: ');
  readln(cp);
  write('Ingrese un valor: ');
  readln(valor);
  writeln('Meses con mas de ', valor, ' envios: ',
          MesesQueSuperan(a, cp, valor));                     { b }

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
  CPConMesVacio(a, cp1, cp2, L);                              { c }
  writeln('CP entre ', cp1, ' y ', cp2, ' con algun mes sin envios:');
  InformarListaCP(L);
end.