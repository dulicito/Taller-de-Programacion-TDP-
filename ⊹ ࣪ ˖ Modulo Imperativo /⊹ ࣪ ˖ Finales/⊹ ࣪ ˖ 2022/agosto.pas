program ApellidoNombre;

{ Final - Mesa agosto - 09/08/2022 - Moto mensajeria

  Un servicio de moto mensajería platense quiere procesar los pedidos entregados. De cada
  pedido se conoce: número del repartidor, dirección de retiro del pedido, dirección de
  entrega del pedido y monto a cobrar por el servicio de entrega. Se pide implementar un
  programa que:
  a. Lea los pedidos (finalizando con dirección de entrega ZZZ) y genere una estructura
  eficiente para la búsqueda por número de repartidor. La estructura debe contener para
  cada número de repartidor la cantidad de pedidos entregados por éste y el monto total
  cobrado por todos sus servicios de entrega.
  A partir de la estructura generada en a), realice módulos independientes para:
  b. Obtener la cantidad de repartidores que recaudaron un monto total que oscila entre
  dos valores ingresados.
  c. Imprimir en pantalla la información de aquellos repartidores cuyo número de
  repartidor oscila entre dos valores ingresados. }

{ DECISIONES:
  Las direcciones son TEXTO y el corte es la direccion de entrega 'ZZZ' -> string.
  a) "Eficiente para la busqueda por numero de repartidor" -> ABB por repartidor
     con UN nodo por repartidor. "Para cada repartidor la cantidad de pedidos y
     el monto total" -> el nodo guarda repartidor, contador y acumulador (las
     direcciones no se guardan: el enunciado no las pide en la estructura).
     Si el repartidor existe se suma 1 y el monto; si no, se crea con 1 y el
     monto. El corte es direccion de entrega = 'ZZZ': se lee primero.
  b) El monto total NO es la clave -> recorrido COMPLETO contando los
     repartidores con monto entre los dos valores. "Oscila entre" no aclara si
     incluye los extremos: se toman INCLUIDOS.
  c) El numero de repartidor ES la clave -> poda. Extremos INCLUIDOS -> poda
     con < y >. Se recorre HI - nodo - HD para imprimir de menor a mayor. }

type
  pedido = record
             repartidor: integer;
             dirRetiro: string;
             dirEntrega: string;
             monto: real;
           end;

  infoRepartidor = record
                     repartidor: integer;
                     cant: integer;
                     total: real;
                   end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoRepartidor;
                HI: arbol;
                HD: arbol;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una direccion al azar; a veces devuelve 'ZZZ' (corte) }
function DireccionAlAzar: string;
begin
  case random(15) of
    0: DireccionAlAzar:= 'ZZZ';
    1: DireccionAlAzar:= 'Calle 7 n 1200';
    2: DireccionAlAzar:= 'Calle 50 n 600';
    3: DireccionAlAzar:= 'Diagonal 74 n 1500';
  else
    DireccionAlAzar:= 'Calle 1 n 900';
  end;
end;

{ Genera un pedido al azar. Primero la direccion de entrega, que es el corte. }
procedure leerPedido (var p: pedido);
begin
  p.dirEntrega:= DireccionAlAzar;
  if (p.dirEntrega <> 'ZZZ') then
  begin
    p.repartidor:= random(30) + 1;             { rango chico para que se repitan }
    p.dirRetiro:= 'Calle 13 n 700';
    p.monto:= random(500000) / 100 + 1000;
  end;
end;

{ ABB por repartidor: si existe suma el pedido; si no, lo crea con este pedido }
procedure InsertarArbol (var a: arbol; p: pedido);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.repartidor:= p.repartidor;
    a^.dato.cant:= 1;
    a^.dato.total:= p.monto;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (p.repartidor = a^.dato.repartidor) then
  begin
    a^.dato.cant:= a^.dato.cant + 1;
    a^.dato.total:= a^.dato.total + p.monto;
  end
  else if (p.repartidor < a^.dato.repartidor) then
    InsertarArbol(a^.HI, p)
  else
    InsertarArbol(a^.HD, p);
end;

{ Recorrido COMPLETO: repartidores con total entre m1 y m2 (incluidos) }
function ContarPorMonto (a: arbol; m1, m2: real): integer;
begin
  if (a = nil) then
    ContarPorMonto:= 0
  else if (a^.dato.total >= m1) and (a^.dato.total <= m2) then
    ContarPorMonto:= 1 + ContarPorMonto(a^.HI, m1, m2) + ContarPorMonto(a^.HD, m1, m2)
  else
    ContarPorMonto:= ContarPorMonto(a^.HI, m1, m2) + ContarPorMonto(a^.HD, m1, m2);
end;

{ Repartidores con numero entre r1 y r2 (incluidos), con poda, en orden }
procedure ImprimirRango (a: arbol; r1, r2: integer);
begin
  if (a <> nil) then
  begin
    if (a^.dato.repartidor < r1) then
      ImprimirRango(a^.HD, r1, r2)                     { muy chico: solo derecha }
    else if (a^.dato.repartidor > r2) then
      ImprimirRango(a^.HI, r1, r2)                     { muy grande: solo izquierda }
    else
    begin
      ImprimirRango(a^.HI, r1, r2);
      writeln('  Repartidor ', a^.dato.repartidor, ': ', a^.dato.cant,
              ' pedidos - $', a^.dato.total:0:2);
      ImprimirRango(a^.HD, r1, r2);
    end;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarPedidos (var a: arbol);
var
  p: pedido;
begin
  a:= nil;
  leerPedido(p);
  while (p.dirEntrega <> 'ZZZ') do
  begin
    InsertarArbol(a, p);
    leerPedido(p);
  end;
end;

{ Inciso b }
function RepartidoresPorMonto (a: arbol; m1, m2: real): integer;
begin
  RepartidoresPorMonto:= ContarPorMonto(a, m1, m2);
end;

{ Inciso c }
procedure InformarRepartidores (a: arbol; r1, r2: integer);
begin
  ImprimirRango(a, r1, r2);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  m1, m2, auxR: real;
  r1, r2, auxI: integer;
begin
  randomize;

  CargarPedidos(a);                                           { a }

  write('Ingrese el monto minimo: ');
  readln(m1);
  write('Ingrese el monto maximo: ');
  readln(m2);
  if (m1 > m2) then
  begin
    auxR:= m1;
    m1:= m2;
    m2:= auxR;
  end;
  writeln('Repartidores con monto total entre ', m1:0:2, ' y ', m2:0:2, ': ',
          RepartidoresPorMonto(a, m1, m2));                   { b }

  write('Ingrese el primer numero de repartidor: ');
  readln(r1);
  write('Ingrese el segundo numero de repartidor: ');
  readln(r2);
  if (r1 > r2) then
  begin
    auxI:= r1;
    r1:= r2;
    r2:= auxI;
  end;
  writeln('Repartidores entre ', r1, ' y ', r2, ':');
  InformarRepartidores(a, r1, r2);                            { c }
end.