program ApellidoNombre;

{ P28 - Feria del Artesano
  Turno F - 10/09/2024

  La Feria del Artesano necesita un sistema para obtener estadísticas sobre las
  artesanías presentadas.
  a)  Implementar un módulo que lea la información de las artesanías. De cada
  artesanía se conoce: número de identificación de la artesanía, DNI del artesano y
  código del material base (1: madera, 2: yeso, 3: cerámica, 4: vidrio, 5: acero, 6:
  porcelana, 7: lana, 8: cartón). La lectura finaliza con el valor 0 para el DNI. Se
  sugiere utilizar el módulo leerArtesania(). El módulo debe retornar dos
  estructuras:
  i.  Un árbol binario de búsqueda ordenado por DNI del artesano. Para cada DNI del
  artesano debe almacenarse la cantidad de artesanías correspondientes al
  DNI.
  ii.  Un vector que almacene para cada material base, el código del material base y
  la cantidad de artesanías del material base.
  b)  Implementar un módulo que reciba el árbol generado en a) y un DNI. El módulo
  debe retornar la cantidad de artesanos con DNI menor al DNI ingresado.
  c)  Implementar un módulo que reciba el vector generado en a), lo ordene por
  cantidad de artesanías de menor a mayor y retorne el nombre de material base
  con mayor cantidad de artesanías. }

{ DECISIONES:
  a) UN solo modulo que lee y arma las DOS estructuras (dos parametros var):
     i.  ABB por DNI con UN nodo por artesano. No pide guardar las artesanias,
         solo CUANTAS: el nodo tiene DNI y contador.
     ii. Vector [1..8] de registros (codigo de material, cantidad). Cada
         posicion guarda su codigo porque en c) el vector se ORDENA y las
         posiciones se mueven. Antes de leer, v[i] tiene codigo i y cantidad 0.
         Mientras se carga todavia no esta ordenado: se suma directo en v[m].
     El corte es DNI = 0: se lee primero.
  b) El DNI ES la clave y se pide "menor" (un solo extremo, sin incluirlo)
     -> poda de un lado: si el DNI del nodo es >= al ingresado, el nodo y todo
     su lado derecho no sirven -> solo se baja por HI. Se pide la cantidad de
     ARTESANOS (no de artesanias): cada nodo que cumple suma 1.
  c) Ordenacion por insercion del vector por cantidad, de MENOR a MAYOR
     (var, porque lo modifica). Ya ordenado, el material con mayor cantidad
     esta en la ULTIMA posicion (8). Se retorna su codigo (los nombres son
     texto y solo se usan integer, real, char y boolean); el nombre se
     muestra con un modulo que traduce el codigo. }

const
  DIMF = 8;

type
  rangoMaterial = 1..DIMF;

  artesania = record
                id: integer;
                dni: integer;
                material: rangoMaterial;
              end;

  { Arbol del inciso a) i }
  infoArtesano = record
                   dni: integer;
                   cant: integer;
                 end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoArtesano;
                HI: arbol;
                HD: arbol;
              end;

  { Vector del inciso a) ii }
  infoMaterial = record
                   material: rangoMaterial;
                   cant: integer;
                 end;

  vectorMateriales = array [rangoMaterial] of infoMaterial;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una artesania al azar. Primero el DNI, que es el corte. }
procedure leerArtesania (var ar: artesania);
begin
  ar.dni:= random(200);                        { 0..199: puede salir el 0 }
  if (ar.dni <> 0) then
  begin
    ar.id:= random(10000) + 1;
    ar.material:= random(8) + 1;
  end;
end;

{ ABB por DNI: si existe suma 1 a su contador; si no, lo crea con 1 }
procedure InsertarArbol (var a: arbol; dni: integer);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= dni;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (dni = a^.dato.dni) then
    a^.dato.cant:= a^.dato.cant + 1
  else if (dni < a^.dato.dni) then
    InsertarArbol(a^.HI, dni)
  else
    InsertarArbol(a^.HD, dni);
end;

{ Cada posicion guarda su codigo de material y cantidad 0 }
procedure InicializarVector (var v: vectorMateriales);
var
  i: rangoMaterial;
begin
  for i:= 1 to DIMF do
  begin
    v[i].material:= i;
    v[i].cant:= 0;
  end;
end;

{ Cuenta los artesanos con DNI < dni, con poda de un lado }
function ContarMenores (a: arbol; dni: integer): integer;
begin
  if (a = nil) then
    ContarMenores:= 0
  else if (a^.dato.dni >= dni) then
    ContarMenores:= ContarMenores(a^.HI, dni)          { no cumple: solo izquierda }
  else
    ContarMenores:= 1 + ContarMenores(a^.HI, dni) + ContarMenores(a^.HD, dni);
end;

{ Ordenacion por INSERCION, por cantidad de MENOR a MAYOR }
procedure OrdenarAscendente (var v: vectorMateriales);
var
  i, j: integer;
  act: infoMaterial;
begin
  for i:= 2 to DIMF do
  begin
    act:= v[i];
    j:= i - 1;
    while (j > 0) and (v[j].cant > act.cant) do     { > : ascendente }
    begin
      v[j + 1]:= v[j];
      j:= j - 1;
    end;
    v[j + 1]:= act;
  end;
end;

{ Muestra el nombre de un material a partir de su codigo }
procedure EscribirMaterial (m: integer);
begin
  case m of
    1: write('madera');
    2: write('yeso');
    3: write('ceramica');
    4: write('vidrio');
    5: write('acero');
    6: write('porcelana');
    7: write('lana');
    8: write('carton');
  end;
end;

procedure InformarVector (v: vectorMateriales);
var
  i: rangoMaterial;
begin
  for i:= 1 to DIMF do
  begin
    write('  ');
    EscribirMaterial(v[i].material);
    writeln(': ', v[i].cant, ' artesanias');
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a: arma las DOS estructuras en la misma lectura }
procedure CargarArtesanias (var a: arbol; var v: vectorMateriales);
var
  ar: artesania;
begin
  a:= nil;
  InicializarVector(v);
  leerArtesania(ar);
  while (ar.dni <> 0) do
  begin
    InsertarArbol(a, ar.dni);                                  { i }
    v[ar.material].cant:= v[ar.material].cant + 1;            { ii }
    leerArtesania(ar);
  end;
end;

{ Inciso b }
function ArtesanosMenores (a: arbol; dni: integer): integer;
begin
  ArtesanosMenores:= ContarMenores(a, dni);
end;

{ Inciso c }
function MaterialMayor (var v: vectorMateriales): integer;
begin
  OrdenarAscendente(v);
  MaterialMayor:= v[DIMF].material;            { la ultima es la de mayor cantidad }
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  v: vectorMateriales;
  dni, mayor: integer;
begin
  randomize;

  CargarArtesanias(a, v);                                     { a }
  writeln('Artesanias por material:');
  InformarVector(v);

  write('Ingrese un DNI: ');
  readln(dni);
  writeln('Artesanos con DNI menor a ', dni, ': ',
          ArtesanosMenores(a, dni));                          { b }

  mayor:= MaterialMayor(v);                                   { c }
  writeln('Vector ordenado de menor a mayor:');
  InformarVector(v);
  write('Material con mayor cantidad de artesanias: ');
  EscribirMaterial(mayor);
  writeln;
end.