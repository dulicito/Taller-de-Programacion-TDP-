program ApellidoNombre;

{ Final - Mesa diciembre - 17/12/2024 - Vehiculos municipalizados (Ensenada)

  La municipalidad de la ciudad de Ensenada desea mantener la información de todos los
  vehículos municipalizados. De cada vehículo se desea conocer: la patente, marca, año de
  fabricación, color de pintura y el DNI del propietario.
  4) Realice un módulo que permita el ingreso de datos de vehículos municipalizados. Los
  datos de los vehículos se ingresan sin orden alguno hasta leer el vehículo con patente
  "ZZZ". Almacene los vehículos en una estructura eficiente para la búsqueda por DNI de
  propietario.
  5) Realice un módulo que reciba la estructura creada en 1) y dos años de fabricación, y
  devuelva la cantidad de vehículos con año de fabricación entre los dos valores recibidos.
  6) Realice un módulo que reciba la estructura creada en 1) y devuelva en una lista los
  vehículos cuyos DNI de propietarios sea menor a uno recibido por parámetro. La lista debe
  quedar ordenada por DNI de propietario.
  Escriba un programa que invoque a los módulos implementados y compruebe el correcto
  funcionamiento del mismo. }

{ DECISIONES:
  La hoja numera 4, 5 y 6 pero habla de "la estructura creada en 1)": se toma
  como un error del enunciado (4 = carga, 5 y 6 usan la estructura de 4).
  Patente, marca y color son TEXTO y el corte es la patente 'ZZZ' -> string.
  4) "Eficiente para la busqueda por DNI" -> ABB por DNI con UN vehiculo por
     nodo. Un propietario puede tener varios vehiculos -> los DNI repetidos
     van a la DERECHA. El corte es patente = 'ZZZ': se lee primero.
  5) El anio NO es la clave -> recorrido COMPLETO. "Entre los dos valores" no
     aclara si incluye los extremos: se toman INCLUIDOS.
  6) El DNI ES la clave y se pide "menor" -> poda de un lado: si el DNI del
     nodo es >= al recibido, ese nodo y todo su lado derecho no sirven ->
     solo se baja por HI. "Ordenada por DNI" (la clave) -> recorrido
     HD - nodo - HI con agregar adelante: la lista queda de menor a mayor. }

type
  vehiculo = record
               patente: string;
               marca: string;
               anio: integer;
               color: string;
               dni: integer;
             end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: vehiculo;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso 6) }
  lista = ^nodoLista;
  nodoLista = record
                dato: vehiculo;
                sig: lista;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

function MarcaAlAzar: string;
var
  x: integer;
begin
  x:= random(4);
  if (x = 0) then
    MarcaAlAzar:= 'Ford'
  else if (x = 1) then
    MarcaAlAzar:= 'Fiat'
  else if (x = 2) then
    MarcaAlAzar:= 'Toyota'
  else
    MarcaAlAzar:= 'Renault';
end;

function ColorAlAzar: string;
var
  x: integer;
begin
  x:= random(4);
  if (x = 0) then
    ColorAlAzar:= 'Blanco'
  else if (x = 1) then
    ColorAlAzar:= 'Negro'
  else if (x = 2) then
    ColorAlAzar:= 'Gris'
  else
    ColorAlAzar:= 'Rojo';
end;

{ Patente al azar; una vez cada 15 devuelve 'ZZZ' (corte) }
function PatenteAlAzar: string;
var
  x: integer;
begin
  x:= random(15);
  if (x = 0) then
    PatenteAlAzar:= 'ZZZ'
  else if (x < 4) then
    PatenteAlAzar:= 'ABC123'
  else if (x < 7) then
    PatenteAlAzar:= 'DEF456'
  else if (x < 10) then
    PatenteAlAzar:= 'GHI789'
  else if (x < 13) then
    PatenteAlAzar:= 'JKL012'
  else
    PatenteAlAzar:= 'MNO345';
end;

{ Genera un vehiculo al azar. Primero la patente, que es el corte. }
procedure leerVehiculo (var v: vehiculo);
begin
  v.patente:= PatenteAlAzar;
  if (v.patente <> 'ZZZ') then
  begin
    v.marca:= MarcaAlAzar;
    v.anio:= random(25) + 2000;                { 2000..2024 }
    v.color:= ColorAlAzar;
    v.dni:= random(100) + 1;                   { rango chico para que se repitan }
  end;
end;

{ ABB por DNI, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; v: vehiculo);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= v;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (v.dni < a^.dato.dni) then
    InsertarArbol(a^.HI, v)
  else
    InsertarArbol(a^.HD, v);
end;

procedure AgregarAdelante (var L: lista; v: vehiculo);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= v;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Recorrido COMPLETO: vehiculos con anio entre a1 y a2 (incluidos) }
function ContarPorAnio (a: arbol; a1, a2: integer): integer;
begin
  if (a = nil) then
    ContarPorAnio:= 0
  else if (a^.dato.anio >= a1) and (a^.dato.anio <= a2) then
    ContarPorAnio:= 1 + ContarPorAnio(a^.HI, a1, a2) + ContarPorAnio(a^.HD, a1, a2)
  else
    ContarPorAnio:= ContarPorAnio(a^.HI, a1, a2) + ContarPorAnio(a^.HD, a1, a2);
end;

{ DNI < x, con poda de un lado. HD - nodo - HI con agregar adelante:
  la lista queda ordenada por DNI de menor a mayor. }
procedure RecorrerMenores (a: arbol; x: integer; var L: lista);
begin
  if (a <> nil) then
  begin
    if (a^.dato.dni >= x) then
      RecorrerMenores(a^.HI, x, L)                     { no cumple: solo izquierda }
    else
    begin
      RecorrerMenores(a^.HD, x, L);
      AgregarAdelante(L, a^.dato);
      RecorrerMenores(a^.HI, x, L);
    end;
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  DNI ', L^.dato.dni, ' - ', L^.dato.patente, ' - ', L^.dato.marca,
            ' - ', L^.dato.anio, ' - ', L^.dato.color);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso 4 }
procedure CargarVehiculos (var a: arbol);
var
  v: vehiculo;
begin
  a:= nil;
  leerVehiculo(v);
  while (v.patente <> 'ZZZ') do
  begin
    InsertarArbol(a, v);
    leerVehiculo(v);
  end;
end;

{ Inciso 5 }
function VehiculosEntreAnios (a: arbol; a1, a2: integer): integer;
begin
  VehiculosEntreAnios:= ContarPorAnio(a, a1, a2);
end;

{ Inciso 6 }
procedure VehiculosDniMenor (a: arbol; x: integer; var L: lista);
begin
  L:= nil;
  RecorrerMenores(a, x, L);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  a1, a2, aux, x: integer;
begin
  randomize;

  CargarVehiculos(a);                                         { 4 }

  write('Ingrese el primer anio: ');
  readln(a1);
  write('Ingrese el segundo anio: ');
  readln(a2);
  if (a1 > a2) then
  begin
    aux:= a1;
    a1:= a2;
    a2:= aux;
  end;
  writeln('Vehiculos fabricados entre ', a1, ' y ', a2, ': ',
          VehiculosEntreAnios(a, a1, a2));                    { 5 }

  write('Ingrese un DNI: ');
  readln(x);
  VehiculosDniMenor(a, x, L);                                 { 6 }
  writeln('Vehiculos con DNI de propietario menor a ', x, ':');
  InformarLista(L);
end.