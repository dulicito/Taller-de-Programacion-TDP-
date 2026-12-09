program ApellidoNombre;   

{ P38 - Ferreteria - RECUPERATORIO
  Recuperatorio (redictado) - Tema 2 - 30/06/2025

  Se desea procesar las ventas de una ferretería. De cada venta se conoce: CUIL del
  cliente, monto de la compra y fecha de la compra. Un cliente puede hacer más de una
  compra, incluso en el mismo día. Realice un programa que contenga:
  a)  Un módulo que lea ventas, hasta leer una venta con CUIL -1, y las almacene en
  una estructura agrupada por mes. En cada mes las ventas deben quedar
  ordenadas por CUIL y debe ser eficiente para la búsqueda.
  b)  Un módulo que reciba la estructura generada en a) y devuelva otra estructura con
  las ventas cuyo monto de compra sea mayor a un valor recibido por parámetro.
  Esta estructura debe ser eficiente para la búsqueda por año.
  c)  Un módulo que reciba la estructura generada en b) y devuelva la cantidad de
  ventas por mes realizadas en un rango de años recibidos por parámetro. }

{ DECISIONES:
  a) vector [1..12] de arboles (ABB) ordenados por CUIL. Como un CUIL puede
     repetirse, los repetidos van a la derecha.
  b) El monto NO es la clave de los arboles de a), asi que se recorren los 12
     arboles completos. La estructura nueva es un ABB por anio donde cada nodo
     guarda el anio y la lista de sus ventas (un nodo por anio).
  c) Vector contador [1..12]. El anio SI es la clave del arbol de b), asi que se
     recorre con poda. Se asume que el rango de anios incluye los extremos. }

type
  rangoMeses = 1..12;
  rangoDias  = 1..31;

  fecha = record
            dia: rangoDias;
            mes: rangoMeses;
            anio: integer;
          end;

  Venta = record
            cuil: integer;
            montoCmpra: real;
            fechaCompra: fecha;
          end;

  { Estructura del inciso a) }
  arbol = ^nodoArbol;
  nodoArbol = record
                dato: Venta;
                HI: arbol;
                HD: arbol;
              end;
  vectorMeses = array [rangoMeses] of arbol;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: Venta;
                sig: lista;
              end;
  anioVentas = record
                 anio: integer;
                 ventas: lista;
               end;
  arbolAnios = ^nodoAnio;
  nodoAnio = record
               dato: anioVentas;
               HI: arbolAnios;
               HD: arbolAnios;
             end;

  { Estructura del inciso c) }
  vectorContador = array [rangoMeses] of integer;


{ ============================================================
  MODULOS AUXILIARES (reutilizables por cualquier inciso)
  ============================================================ }

{ Modulo provisto por la catedra (se completo el type Venta) }
procedure LeerVenta (var v: Venta);
begin
  v.cuil:= random(1000) - 1;
  if (v.cuil <> -1) then
  begin
    v.montoCmpra:= random(10000) + 5000;
    v.fechaCompra.dia:= random(28) + 1;
    v.fechaCompra.mes:= random(12) + 1;
    v.fechaCompra.anio:= random(24) + 2000;
  end;
end;

{ Inicializa en nil las 12 posiciones del vector de arboles }
procedure InicializarVectorMeses (var vm: vectorMeses);
var
  m: rangoMeses;
begin
  for m:= 1 to 12 do
    vm[m]:= nil;
end;

{ Inicializa en 0 las 12 posiciones del vector contador }
procedure InicializarContador (var vc: vectorContador);
var
  m: rangoMeses;
begin
  for m:= 1 to 12 do
    vc[m]:= 0;
end;

{ Inserta una venta en un ABB ordenado por CUIL (repetidos a la derecha) }
procedure InsertarPorCuil (var a: arbol; v: Venta);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= v;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (v.cuil < a^.dato.cuil) then
    InsertarPorCuil(a^.HI, v)
  else
    InsertarPorCuil(a^.HD, v);
end;

{ Agrega una venta al principio de una lista }
procedure AgregarAdelante (var L: lista; v: Venta);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= v;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Inserta una venta en el ABB por anio: si el anio ya existe, la agrega a su lista;
  si no existe, crea el nodo del anio }
procedure InsertarPorAnio (var a: arbolAnios; v: Venta);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.anio:= v.fechaCompra.anio;
    a^.dato.ventas:= nil;
    AgregarAdelante(a^.dato.ventas, v);
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (v.fechaCompra.anio = a^.dato.anio) then
    AgregarAdelante(a^.dato.ventas, v)
  else if (v.fechaCompra.anio < a^.dato.anio) then
    InsertarPorAnio(a^.HI, v)
  else
    InsertarPorAnio(a^.HD, v);
end;

{ Recorre TODO un arbol por CUIL (el monto no es la clave) e inserta en el
  arbol por anio las ventas con monto mayor al valor recibido }
procedure FiltrarPorMonto (a: arbol; valor: real; var aa: arbolAnios);
begin
  if (a <> nil) then
  begin
    if (a^.dato.montoCmpra > valor) then
      InsertarPorAnio(aa, a^.dato);
    FiltrarPorMonto(a^.HI, valor, aa);
    FiltrarPorMonto(a^.HD, valor, aa);
  end;
end;

{ Suma 1 en la posicion del mes de cada venta de la lista }
procedure ContarPorMesEnLista (L: lista; var vc: vectorContador);
begin
  while (L <> nil) do
  begin
    vc[L^.dato.fechaCompra.mes]:= vc[L^.dato.fechaCompra.mes] + 1;
    L:= L^.sig;
  end;
end;

{ Recorre con poda el arbol por anio (el anio es la clave) y cuenta por mes
  las ventas de los anios entre anio1 y anio2 (incluidos) }
procedure ContarEnRango (a: arbolAnios; anio1, anio2: integer; var vc: vectorContador);
begin
  if (a <> nil) then
  begin
    if (a^.dato.anio < anio1) then
      ContarEnRango(a^.HD, anio1, anio2, vc)        { a la izquierda son todos menores }
    else if (a^.dato.anio > anio2) then
      ContarEnRango(a^.HI, anio1, anio2, vc)        { a la derecha son todos mayores }
    else
    begin
      ContarPorMesEnLista(a^.dato.ventas, vc);
      ContarEnRango(a^.HI, anio1, anio2, vc);
      ContarEnRango(a^.HD, anio1, anio2, vc);
    end;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarVentas (var vm: vectorMeses);
var
  ven: Venta;
begin
  InicializarVectorMeses(vm);
  LeerVenta(ven);
  while (ven.cuil <> -1) do
  begin
    InsertarPorCuil(vm[ven.fechaCompra.mes], ven);   { va al arbol de su mes }
    LeerVenta(ven);
  end;
end;

{ Inciso b }
procedure GenerarPorAnio (vm: vectorMeses; valor: real; var aa: arbolAnios);
var
  m: rangoMeses;
begin
  aa:= nil;
  for m:= 1 to 12 do
    FiltrarPorMonto(vm[m], valor, aa);
end;

{ Inciso c }
procedure VentasPorMesEnRango (aa: arbolAnios; anio1, anio2: integer; var vc: vectorContador);
begin
  InicializarContador(vc);
  ContarEnRango(aa, anio1, anio2, vc);
end;


{ ==================== Programa principal ==================== }
var
  vm: vectorMeses;
  aa: arbolAnios;
  vc: vectorContador;
  valor: real;
  anio1, anio2, aux: integer;
  m: rangoMeses;
begin
  randomize;

  CargarVentas(vm);                                   { a }

  write('Ingrese el monto minimo: ');
  readln(valor);
  GenerarPorAnio(vm, valor, aa);                      { b }

  write('Ingrese el primer anio del rango: ');
  readln(anio1);
  write('Ingrese el segundo anio del rango: ');
  readln(anio2);
  if (anio1 > anio2) then
  begin
    aux:= anio1;
    anio1:= anio2;
    anio2:= aux;
  end;
  VentasPorMesEnRango(aa, anio1, anio2, vc);          { c }

  writeln('Ventas por mes entre ', anio1, ' y ', anio2, ':');
  for m:= 1 to 12 do
    writeln('  Mes ', m, ': ', vc[m]);
end.