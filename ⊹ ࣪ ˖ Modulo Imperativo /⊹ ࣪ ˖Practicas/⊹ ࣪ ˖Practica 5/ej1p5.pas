program ApellidoNombre;

{ Adicionales - Ejercicio 1 - Oficinas

  1) El administrador de un edificio de oficinas tiene la información del pago de expensas.
  Implementar un programa con:
  a) Un módulo que retorne un vector, sin orden, con a lo sumo las 300 oficinas. Se deben
  cargar, para cada oficina, el código de identificación, DNI del propietario y valor de la
  expensa. La lectura finaliza cuando llega el código de identificación 0.
  b) Un módulo que reciba el vector retornado en inciso a) y retorne dicho vector ordenado
  por código de identificación de la oficina.
  c) Un módulo que realice una búsqueda dicotómica. Este módulo debe recibir el vector
  generado en el inciso b) y un código de identificación de oficina. En caso de
  encontrarlo, debe retornar la posición del vector donde se encuentra y en caso
  contrario debe retornar 0. Luego el programa debe informar el DNI del propietario o un
  cartel indicando que no se encontró la oficina.
  d) Un módulo recursivo que retorne el monto total acumulado de las expensas. }

{ DECISIONES:
  a) "A lo sumo 300" -> vector [1..300] con DIMENSION LOGICA. La carga termina
     con codigo 0 O cuando se llenan las 300 posiciones. "Sin orden" -> se
     agrega al final, en el orden en que llegan.
  b) Ordenacion por INSERCION por codigo, de menor a mayor (la busqueda
     dicotomica de c) necesita el vector ordenado ASCENDENTE).
  c) Busqueda dicotomica: se mira el medio; si el codigo buscado es menor se
     sigue por la mitad izquierda, si es mayor por la derecha. Termina al
     encontrarlo o cuando el intervalo queda vacio (ini > fin). Devuelve la
     posicion o 0.
  d) RECURSIVO sobre el vector: la expensa de la posicion pos mas la suma del
     resto; caso base pos > dimL -> 0. El vector se pasa por referencia (var)
     para no copiarlo en cada llamada. }

const
  DIMF = 300;

type
  oficina = record
              codigo: integer;
              dni: integer;
              expensa: real;
            end;

  vectorOficinas = array [1..DIMF] of oficina;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una oficina al azar. Primero el codigo, que es el corte. }
procedure leerOficina (var o: oficina);
begin
  o.codigo:= random(500);                      { 0..499: puede salir el 0 }
  if (o.codigo <> 0) then
  begin
    o.dni:= random(1000) + 1;
    o.expensa:= random(100000) / 100 + 1000;
  end;
end;

procedure InformarVector (v: vectorOficinas; dimL: integer);
var
  i: integer;
begin
  for i:= 1 to dimL do
    writeln('  Oficina ', v[i].codigo, ' - dni ', v[i].dni,
            ' - $', v[i].expensa:0:2);
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarOficinas (var v: vectorOficinas; var dimL: integer);
var
  o: oficina;
begin
  dimL:= 0;
  leerOficina(o);
  while (o.codigo <> 0) and (dimL < DIMF) do
  begin
    dimL:= dimL + 1;
    v[dimL]:= o;
    leerOficina(o);
  end;
end;

{ Inciso b: INSERCION por codigo, de menor a mayor }
procedure OrdenarPorCodigo (var v: vectorOficinas; dimL: integer);
var
  i, j: integer;
  act: oficina;
begin
  for i:= 2 to dimL do
  begin
    act:= v[i];
    j:= i - 1;
    while (j > 0) and (v[j].codigo > act.codigo) do
    begin
      v[j + 1]:= v[j];
      j:= j - 1;
    end;
    v[j + 1]:= act;
  end;
end;

{ Inciso c: busqueda DICOTOMICA en el vector ordenado. Devuelve la posicion o 0. }
function BusquedaDicotomica (v: vectorOficinas; dimL, cod: integer): integer;
var
  ini, fin, medio: integer;
begin
  ini:= 1;
  fin:= dimL;
  medio:= (ini + fin) div 2;
  while (ini <= fin) and (v[medio].codigo <> cod) do
  begin
    if (cod < v[medio].codigo) then
      fin:= medio - 1                          { esta en la mitad izquierda }
    else
      ini:= medio + 1;                         { esta en la mitad derecha }
    medio:= (ini + fin) div 2;
  end;
  if (ini <= fin) then
    BusquedaDicotomica:= medio
  else
    BusquedaDicotomica:= 0;
end;

{ Inciso d: RECURSIVO, suma de las expensas desde pos hasta dimL }
function SumaExpensas (var v: vectorOficinas; pos, dimL: integer): real;
begin
  if (pos > dimL) then
    SumaExpensas:= 0                           { caso base }
  else
    SumaExpensas:= v[pos].expensa + SumaExpensas(v, pos + 1, dimL);
end;


{ ==================== Programa principal ==================== }
var
  v: vectorOficinas;
  dimL, cod, pos: integer;
begin
  randomize;

  CargarOficinas(v, dimL);                                    { a }

  OrdenarPorCodigo(v, dimL);                                  { b }
  writeln('Oficinas ordenadas por codigo (', dimL, '):');
  InformarVector(v, dimL);

  write('Ingrese un codigo de oficina: ');
  readln(cod);
  pos:= BusquedaDicotomica(v, dimL, cod);                     { c }
  if (pos = 0) then
    writeln('No se encontro la oficina ', cod)
  else
    writeln('DNI del propietario: ', v[pos].dni);

  writeln('Total de expensas: $', SumaExpensas(v, 1, dimL):0:2);   { d }
end.