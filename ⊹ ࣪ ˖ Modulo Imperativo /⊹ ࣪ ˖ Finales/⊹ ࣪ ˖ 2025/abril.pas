program ApellidoNombre;

{ Final - Mesa abril - 01/04/2025 - Vehiculos municipalizados (La Plata)

  La municipalidad de la ciudad de La Plata desea mantener la información de todos los vehículos
  municipalizados. De cada vehículo se desea conocer: la patente, marca, año de fabricación, valor
  fiscal y el DNI del propietario.
  1) Realice un módulo que permita el ingreso de datos de vehículos municipalizados. Los datos
  de los vehículos se ingresan sin orden alguno hasta leer el vehículo con patente "ZZZ".
  Almacene los vehículos en una estructura eficiente para la búsqueda por valor fiscal.
  2) Realice un módulo que reciba la estructura creada en 1) y dos valores fiscales, y devuelva la
  cantidad de vehículos cuyo valor fiscal esté entre los dos valores recibidos.
  3) Realice un módulo que reciba la estructura creada en 1) y devuelva en una lista los
  vehículos cuyo año de fabricación sea menor a uno recibido por parámetro. La lista debe
  quedar ordenada por valor fiscal de propietario.
  Escriba un programa que invoque a los módulos implementados y compruebe el correcto
  funcionamiento del mismo. }

{ DECISIONES:
  Patente y marca son TEXTO y el corte es la patente 'ZZZ' -> string.
  El valor fiscal es real (es un monto).
  "Valor fiscal de propietario" en 3) se toma como el valor fiscal del
  VEHICULO (el propietario no tiene valor fiscal): error de redaccion.
  1) "Eficiente para la busqueda por valor fiscal" -> ABB por valor fiscal,
     UN vehiculo por nodo; los valores repetidos van a la DERECHA.
     El corte es patente = 'ZZZ': se lee primero.
  2) El valor fiscal ES la clave -> poda. "Entre" no aclara si incluye los
     extremos: se toman INCLUIDOS -> poda con < y >.
  3) El anio NO es la clave -> hay que visitar TODOS los nodos. Pero la lista
     se ordena por valor fiscal, que SI es la clave -> no hace falta insertar
     ordenado: se recorre HD - nodo - HI con agregar adelante y la lista queda
     de MENOR a MAYOR valor fiscal. "Menor" -> estricto (anio < x). }

type
  vehiculo = record
               patente: string;
               marca: string;
               anio: integer;
               valorFiscal: real;
               dni: integer;
             end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: vehiculo;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso 3) }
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
    v.valorFiscal:= random(9000) * 1000.0 + 500000.0;   { real: no desborda integer }
    v.dni:= random(30000) + 1;
  end;
end;

{ ABB por valor fiscal, repetidos a la derecha }
procedure InsertarArbol (var a: arbol; v: vehiculo);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato:= v;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (v.valorFiscal < a^.dato.valorFiscal) then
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

{ Valor fiscal entre v1 y v2 (INCLUIDOS), con poda }
function ContarRango (a: arbol; v1, v2: real): integer;
begin
  if (a = nil) then
    ContarRango:= 0
  else if (a^.dato.valorFiscal < v1) then
    ContarRango:= ContarRango(a^.HD, v1, v2)           { muy chico: solo derecha }
  else if (a^.dato.valorFiscal > v2) then
    ContarRango:= ContarRango(a^.HI, v1, v2)           { muy grande: solo izquierda }
  else
    ContarRango:= 1 + ContarRango(a^.HI, v1, v2) + ContarRango(a^.HD, v1, v2);
end;

{ Recorrido COMPLETO (el anio no es la clave), en orden HD - nodo - HI con
  agregar adelante: la lista queda de menor a mayor valor fiscal. }
procedure RecorrerAnioMenor (a: arbol; x: integer; var L: lista);
begin
  if (a <> nil) then
  begin
    RecorrerAnioMenor(a^.HD, x, L);
    if (a^.dato.anio < x) then
      AgregarAdelante(L, a^.dato);
    RecorrerAnioMenor(a^.HI, x, L);
  end;
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    writeln('  $', L^.dato.valorFiscal:0:2, ' - ', L^.dato.patente, ' - ',
            L^.dato.marca, ' - ', L^.dato.anio, ' - DNI ', L^.dato.dni);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso 1 }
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

{ Inciso 2 }
function VehiculosEntreValores (a: arbol; v1, v2: real): integer;
begin
  VehiculosEntreValores:= ContarRango(a, v1, v2);
end;

{ Inciso 3 }
procedure VehiculosAnioMenor (a: arbol; x: integer; var L: lista);
begin
  L:= nil;
  RecorrerAnioMenor(a, x, L);
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  v1, v2, aux: real;
  x: integer;
begin
  randomize;

  CargarVehiculos(a);                                         { 1 }

  write('Ingrese el primer valor fiscal: ');
  readln(v1);
  write('Ingrese el segundo valor fiscal: ');
  readln(v2);
  if (v1 > v2) then
  begin
    aux:= v1;
    v1:= v2;
    v2:= aux;
  end;
  writeln('Vehiculos con valor fiscal entre ', v1:0:2, ' y ', v2:0:2, ': ',
          VehiculosEntreValores(a, v1, v2));                  { 2 }

  write('Ingrese un anio: ');
  readln(x);
  VehiculosAnioMenor(a, x, L);                                { 3 }
  writeln('Vehiculos fabricados antes de ', x, ' (por valor fiscal):');
  InformarLista(L);
end.