program ApellidoNombre;

{ Final - Mesa febrero (1ra) - 10/02/2026 - Robot fiscalizador (mensajes)

  Un robot fiscalizador recibe mensajes de diez robots trabajadores. En cada mensaje recibe: id del
  robot trabajador (1..10), cantidad de flores juntadas, cantidad de papeles juntados y esquina
  (calle (1..100), avenida (1..100)) donde se llevó a cabo la recolección. Los robots trabajadores
  envían un mensaje por cada esquina visitada. Cada robot puede visitar más de una esquina,
  incluso la misma esquina más de una vez.
  Implemente en pascal un programa que contenga:
  a) Un módulo que simule al azar la llegada de 100 mensajes en total. Almacene toda la
  información en una estructura que permita la búsqueda eficiente de mensajes por cantidad de
  flores juntadas.
  b) Un módulo que reciba la estructura generada en a) y devuelva la cantidad de mensajes cuya
  cantidad de flores juntadas está dentro de un rango recibido por parámetro.
  c) Un módulo que reciba la estructura generada en a) y devuelva otra estructura agrupada por
  id de robot, dónde para cada robot se almacenen los mensajes cuya cantidad de papeles
  supera un valor recibido por parámetro. Para cada robot, sus mensajes deben quedar
  ordenados por cantidad de flores juntadas de manera decreciente. }

{ DECISIONES:
  La esquina es un registro (calle 1..100, avenida 1..100).
  a) Son EXACTAMENTE 100 mensajes -> for de 1 a 100 (no hay corte).
     "Busqueda eficiente por cantidad de flores" -> ABB por flores, UN mensaje
     por nodo; las cantidades repetidas van a la DERECHA. Se guarda TODA la
     informacion del mensaje (incluido el id).
  b) Las flores SON la clave -> poda. "Dentro de un rango" -> extremos
     INCLUIDOS -> poda con < y >.
  c) "Agrupada por id de robot" (1..10) -> vector [1..10] de listas, todas en
     nil antes de cargar. En las listas no se guarda el id (es el indice).
     Los papeles NO son la clave -> hay que visitar TODOS los nodos.
     "Supera un valor" -> estricto (papeles > valor).
     Cada lista se ordena por flores, que SI es la clave, de forma
     DECRECIENTE -> recorrido HI - nodo - HD con agregar adelante: el ultimo
     agregado (el de mas flores) queda primero. Como TODAS las listas se
     arman en el MISMO recorrido en orden, cada una queda ordenada sin
     insertar ordenado. }

const
  ROBOTS = 10;
  MENSAJES = 100;

type
  rangoRobot = 1..ROBOTS;
  rango100 = 1..100;

  esquina = record
              calle: rango100;
              avenida: rango100;
            end;

  mensaje = record
              id: rangoRobot;
              flores: integer;
              papeles: integer;
              esq: esquina;
            end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: mensaje;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso c) (sin el id, que es el indice del vector) }
  infoMensaje = record
                  flores: integer;
                  papeles: integer;
                  esq: esquina;
                end;

  lista = ^nodoLista;
  nodoLista = record
                dato: infoMensaje;
                sig: lista;
              end;

  vectorRobots = array [rangoRobot] of lista;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Simula un mensaje al azar }
procedure generarMensaje (var m: mensaje);
begin
  m.id:= random(ROBOTS) + 1;
  m.flores:= random(30);                       { 0..29 }
  m.papeles:= random(30);                      { 0..29 }
  m.esq.calle:= random(100) + 1;
  m.esq.avenida:= random(100) + 1;
end;

{ ABB por cantidad de flores, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; m: mensaje);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= m;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (m.flores < a^.dato.flores) then
    InsertarArbol(a^.HI, m)
  else
    InsertarArbol(a^.HD, m);
end;

{ Flores entre f1 y f2 (INCLUIDOS), con poda }
function ContarRango (a: arbol; f1, f2: integer): integer;
begin
  if (a = nil) then
    ContarRango:= 0
  else if (a^.dato.flores < f1) then
    ContarRango:= ContarRango(a^.HD, f1, f2)           { muy pocas: solo derecha }
  else if (a^.dato.flores > f2) then
    ContarRango:= ContarRango(a^.HI, f1, f2)           { demasiadas: solo izquierda }
  else
    ContarRango:= 1 + ContarRango(a^.HI, f1, f2) + ContarRango(a^.HD, f1, f2);
end;

procedure InicializarVector (var v: vectorRobots);
var
  r: rangoRobot;
begin
  for r:= 1 to ROBOTS do
    v[r]:= nil;
end;

procedure AgregarAdelante (var L: lista; im: infoMensaje);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= im;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Recorrido COMPLETO (los papeles no son la clave), en orden HI - nodo - HD
  con agregar adelante en la lista del robot: cada lista queda ordenada por
  flores de MAYOR a MENOR. }
procedure Repartir (a: arbol; valor: integer; var v: vectorRobots);
var
  im: infoMensaje;
begin
  if (a <> nil) then
  begin
    Repartir(a^.HI, valor, v);
    if (a^.dato.papeles > valor) then
    begin
      im.flores:= a^.dato.flores;
      im.papeles:= a^.dato.papeles;
      im.esq:= a^.dato.esq;
      AgregarAdelante(v[a^.dato.id], im);
    end;
    Repartir(a^.HD, valor, v);
  end;
end;

procedure InformarVector (v: vectorRobots);
var
  r: rangoRobot;
  L: lista;
begin
  for r:= 1 to ROBOTS do
  begin
    writeln('  Robot ', r, ':');
    L:= v[r];
    if (L = nil) then
      writeln('    Sin mensajes');
    while (L <> nil) do
    begin
      writeln('    ', L^.dato.flores, ' flores - ', L^.dato.papeles, ' papeles - (',
              L^.dato.esq.calle, ',', L^.dato.esq.avenida, ')');
      L:= L^.sig;
    end;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: exactamente 100 mensajes }
procedure CargarMensajes (var a: arbol);
var
  i: integer;
  m: mensaje;
begin
  a:= nil;
  for i:= 1 to MENSAJES do
  begin
    generarMensaje(m);
    InsertarArbol(a, m);
  end;
end;

{ Inciso b }
function MensajesEnRango (a: arbol; f1, f2: integer): integer;
begin
  MensajesEnRango:= ContarRango(a, f1, f2);
end;

{ Inciso c }
procedure MensajesPorRobot (a: arbol; valor: integer; var v: vectorRobots);
begin
  InicializarVector(v);
  Repartir(a, valor, v);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorRobots;
  f1, f2, aux, valor: integer;
begin
  randomize;

  CargarMensajes(a);                                          { a }

  write('Ingrese la cantidad minima de flores: ');
  readln(f1);
  write('Ingrese la cantidad maxima de flores: ');
  readln(f2);
  if (f1 > f2) then
  begin
    aux:= f1;
    f1:= f2;
    f2:= aux;
  end;
  writeln('Mensajes con flores entre ', f1, ' y ', f2, ': ',
          MensajesEnRango(a, f1, f2));                        { b }

  write('Ingrese una cantidad de papeles: ');
  readln(valor);
  MensajesPorRobot(a, valor, v);                              { c }
  writeln('Mensajes con mas de ', valor, ' papeles, por robot (flores decreciente):');
  InformarVector(v);
end.