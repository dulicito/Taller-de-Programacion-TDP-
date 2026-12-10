program ApellidoNombre;

{ Practica Ordenacion - Ejercicio 4 - Libreria

  Una librería requiere el procesamiento de la información de sus productos. De cada
  producto se conoce el código del producto, código de rubro (del 1 al 6) y precio.
  Implementar un programa que invoque a módulos para cada uno de los siguientes
  puntos:
  a. Lea los datos de los productos y los almacene ordenados por código de
  producto y agrupados por rubro, en una estructura de datos adecuada. El
  ingreso de los productos finaliza cuando se lee el precio -1.
  b. Una vez almacenados, muestre los códigos de los productos pertenecientes a
  cada rubro.
  c. Genere un vector (de a lo sumo 20 elementos) con los productos del rubro 3.
  Considerar que puede haber más o menos de 20 productos del rubro 3. Si la
  cantidad de productos del rubro 3 es mayor a 20, se debe almacenar los
  primeros 20 que están en la lista e ignore el resto.
  d. Ordenar, por precio, los elementos del vector generado en c) utilizando el
  método visto en la teoría.
  e. Muestre los precios del vector resultante del punto d).
  f. Calcule el promedio de los precios del vector resultante del punto d). }

{ DECISIONES:
  a) "Agrupados por rubro" (1..6) -> vector [1..6] de listas, en nil antes de
     leer. "Ordenados por codigo" -> cada lista con insertar ordenado por
     codigo (ascendente). El corte es precio = -1: se lee primero.
  b) Recorrer las 6 listas mostrando los codigos.
  c) Vector [1..20] con DIMENSION LOGICA. Se recorre la lista del rubro 3
     mientras no se termine Y no se llene el vector (los primeros 20).
  d) Ordenacion por INSERCION (metodo de la teoria) por precio, de MENOR a
     MAYOR, usando la dimension logica.
  e) Recorrer el vector hasta dimL mostrando los precios.
  f) Suma de los precios / dimL. Si el vector esta vacio, el promedio es 0
     (evita dividir por 0). }

const
  RUBROS = 6;
  DIMF = 20;

type
  rangoRubro = 1..RUBROS;

  producto = record
               codigo: integer;
               rubro: rangoRubro;
               precio: real;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: producto;
                sig: lista;
              end;

  vectorRubros = array [rangoRubro] of lista;

  vectorProductos = array [1..DIMF] of producto;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un producto al azar. Primero el precio, que es el corte. }
procedure leerProducto (var p: producto);
var
  x: integer;
begin
  x:= random(80);                              { 0..79 }
  if (x = 0) then
    p.precio:= -1                              { corte }
  else
  begin
    p.precio:= x * 125 / 10;
    p.codigo:= random(500) + 1;
    p.rubro:= random(RUBROS) + 1;
  end;
end;

procedure InicializarVector (var v: vectorRubros);
var
  r: rangoRubro;
begin
  for r:= 1 to RUBROS do
    v[r]:= nil;
end;

{ Inserta en la lista manteniendo el orden ascendente por codigo }
procedure InsertarOrdenado (var L: lista; p: producto);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= p;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.codigo < p.codigo) do
  begin
    ant:= act;
    act:= act^.sig;
  end;
  if (ant = nil) then
    L:= nuevo
  else
    ant^.sig:= nuevo;
  nuevo^.sig:= act;
end;

{ Ordenacion por INSERCION por precio, de MENOR a MAYOR }
procedure OrdenarInsercion (var vp: vectorProductos; dimL: integer);
var
  i, j: integer;
  act: producto;
begin
  for i:= 2 to dimL do
  begin
    act:= vp[i];
    j:= i - 1;
    while (j > 0) and (vp[j].precio > act.precio) do         { > : ascendente }
    begin
      vp[j + 1]:= vp[j];
      j:= j - 1;
    end;
    vp[j + 1]:= act;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarProductos (var v: vectorRubros);
var
  p: producto;
begin
  InicializarVector(v);
  leerProducto(p);
  while (p.precio <> -1) do
  begin
    InsertarOrdenado(v[p.rubro], p);
    leerProducto(p);
  end;
end;

{ Inciso b }
procedure MostrarRubros (v: vectorRubros);
var
  r: rangoRubro;
  L: lista;
begin
  for r:= 1 to RUBROS do
  begin
    write('Rubro ', r, ':');
    L:= v[r];
    while (L <> nil) do
    begin
      write(' ', L^.dato.codigo);
      L:= L^.sig;
    end;
    writeln;
  end;
end;

{ Inciso c }
procedure GenerarVectorRubro3 (v: vectorRubros; var vp: vectorProductos;
                               var dimL: integer);
var
  L: lista;
begin
  dimL:= 0;
  L:= v[3];
  while (L <> nil) and (dimL < DIMF) do          { hasta que termine o se llene }
  begin
    dimL:= dimL + 1;
    vp[dimL]:= L^.dato;
    L:= L^.sig;
  end;
end;

{ Inciso d }
procedure OrdenarPorPrecio (var vp: vectorProductos; dimL: integer);
begin
  OrdenarInsercion(vp, dimL);
end;

{ Inciso e }
procedure MostrarPrecios (vp: vectorProductos; dimL: integer);
var
  i: integer;
begin
  for i:= 1 to dimL do
    writeln('  $', vp[i].precio:0:2);
end;

{ Inciso f }
function PromedioPrecios (vp: vectorProductos; dimL: integer): real;
var
  i: integer;
  suma: real;
begin
  if (dimL = 0) then
    PromedioPrecios:= 0
  else
  begin
    suma:= 0;
    for i:= 1 to dimL do
      suma:= suma + vp[i].precio;
    PromedioPrecios:= suma / dimL;
  end;
end;


{ ==================== Programa principal ==================== }
var
  v: vectorRubros;
  vp: vectorProductos;
  dimL: integer;
begin
  randomize;

  CargarProductos(v);                                         { a }

  MostrarRubros(v);                                           { b }

  GenerarVectorRubro3(v, vp, dimL);                           { c }

  OrdenarPorPrecio(vp, dimL);                                 { d }

  writeln('Precios del rubro 3 ordenados (', dimL, ' productos):');
  MostrarPrecios(vp, dimL);                                   { e }

  writeln('Promedio de precios: $', PromedioPrecios(vp, dimL):0:2);   { f }
end.