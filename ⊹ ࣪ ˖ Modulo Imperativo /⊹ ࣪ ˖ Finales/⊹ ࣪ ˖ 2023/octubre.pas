program ApellidoNombre;

{ Final - Mesa octubre - 12/10/2023 - Teatro Musicalisimo (recitales)

  El teatro Musicalísimo ofrece sus instalaciones para que bandas de música puedan dar sus
  recitales. De cada recital se conoce: el nombre de la banda, la fecha del recital, la
  cantidad de canciones tocadas y el monto recaudado por la venta de entradas.
  a. Implemente un módulo que lea registros de recitales de manera sucesiva hasta que se
  ingrese "ZZZ" como nombre de banda. Los recitales se pueden leer en cualquier orden.
  Todos los recitales leídos deben almacenarse en una estructura que permita el recorrido
  óptimo por monto recaudado.
  b. Implemente un módulo que reciba la estructura cargada y dos valores (ej: 200 y 500) y
  devuelva una lista con todos los recitales cuyo monto recaudado se encuentra entre esos
  dos valores leídos (ambos inclusive). La lista resultante debe estar ordenada por monto
  de mayor a menor.
  c. Implemente un módulo recursivo que reciba la lista creada en b) y devuelva la cantidad
  de recitales que tocaron más de 12 canciones. }

{ DECISIONES:
  El nombre de la banda es TEXTO y el corte es 'ZZZ' -> string.
  La fecha es un registro (dia, mes, anio).
  a) "Recorrido optimo por monto recaudado" -> ABB por monto (real), con UN
     recital por nodo; los montos repetidos van a la derecha.
     El corte es nombre = 'ZZZ': se lee primero.
  b) El monto ES la clave y el rango es INCLUSIVE -> poda con < y >.
     "Ordenada de MAYOR a MENOR" -> se recorre HI - nodo - HD y se agrega
     ADELANTE: el ultimo agregado (el mas grande) queda primero.
  c) RECURSIVO sobre la lista de b): cuenta los recitales con canciones > 12. }

type
  fecha = record
            dia: integer;
            mes: integer;
            anio: integer;
          end;

  recital = record
              banda: string;
              fec: fecha;
              canciones: integer;
              monto: real;
            end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: recital;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: recital;
                sig: lista;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function BandaAlAzar: string;
begin
  case random(12) of
    0: BandaAlAzar:= 'ZZZ';                    { corte }
    1: BandaAlAzar:= 'Los Piojos';
    2: BandaAlAzar:= 'La Renga';
    3: BandaAlAzar:= 'Divididos';
    4: BandaAlAzar:= 'Babasonicos';
  else
    BandaAlAzar:= 'Banda local';
  end;
end;

{ Genera un recital al azar. Primero el nombre de la banda, que es el corte. }
procedure leerRecital (var r: recital);
begin
  r.banda:= BandaAlAzar;
  if (r.banda <> 'ZZZ') then
  begin
    r.fec.dia:= random(28) + 1;
    r.fec.mes:= random(12) + 1;
    r.fec.anio:= 2023;
    r.canciones:= random(25) + 1;
    r.monto:= random(80000) / 100 + 100;       { 100 .. 899.99 }
  end;
end;

{ ABB por monto, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; r: recital);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= r;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (r.monto < a^.dato.monto) then
    InsertarArbol(a^.HI, r)
  else
    InsertarArbol(a^.HD, r);
end;

procedure AgregarAdelante (var L: lista; r: recital);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= r;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Montos entre m1 y m2 (INCLUSIVE), con poda.
  HI - nodo - HD con agregar adelante: la lista queda de MAYOR a MENOR. }
procedure RecorrerRango (a: arbol; m1, m2: real; var L: lista);
begin
  if (a <> nil) then
  begin
    if (a^.dato.monto < m1) then
      RecorrerRango(a^.HD, m1, m2, L)                  { muy chico: solo derecha }
    else if (a^.dato.monto > m2) then
      RecorrerRango(a^.HI, m1, m2, L)                  { muy grande: solo izquierda }
    else
    begin
      RecorrerRango(a^.HI, m1, m2, L);
      AgregarAdelante(L, a^.dato);
      RecorrerRango(a^.HD, m1, m2, L);
    end;
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  ', L^.dato.banda, ' - $', L^.dato.monto:0:2, ' - ',
            L^.dato.canciones, ' canciones');
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarRecitales (var a: arbol);
var
  r: recital;
begin
  a:= nil;
  leerRecital(r);
  while (r.banda <> 'ZZZ') do
  begin
    InsertarArbol(a, r);
    leerRecital(r);
  end;
end;

{ Inciso b }
procedure RecitalesEnRango (a: arbol; m1, m2: real; var L: lista);
begin
  L:= nil;
  RecorrerRango(a, m1, m2, L);
end;

{ Inciso c: RECURSIVO sobre la lista }
function MasDe12Canciones (L: lista): integer;
begin
  if (L = nil) then
    MasDe12Canciones:= 0
  else if (L^.dato.canciones > 12) then
    MasDe12Canciones:= 1 + MasDe12Canciones(L^.sig)
  else
    MasDe12Canciones:= MasDe12Canciones(L^.sig);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  m1, m2, aux: real;
begin
  randomize;

  CargarRecitales(a);                                         { a }

  write('Ingrese el primer monto: ');
  readln(m1);
  write('Ingrese el segundo monto: ');
  readln(m2);
  if (m1 > m2) then
  begin
    aux:= m1;
    m1:= m2;
    m2:= aux;
  end;
  RecitalesEnRango(a, m1, m2, L);                             { b }
  writeln('Recitales con monto entre ', m1:0:2, ' y ', m2:0:2, ' (mayor a menor):');
  InformarLista(L);

  writeln('Recitales con mas de 12 canciones: ', MasDe12Canciones(L));   { c }
end.