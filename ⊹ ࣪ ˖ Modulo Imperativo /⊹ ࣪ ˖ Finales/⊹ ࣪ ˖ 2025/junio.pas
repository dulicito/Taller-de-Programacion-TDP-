program ApellidoNombre;

{ Final - Mesa junio - 27/06/2025 - Correo Argentino (paquetes por DNI de emisor)

  Correo Argentino desea analizar la información de los paquetes enviados durante 2024. De cada
  paquete enviado se conoce: código de envío, DNI del emisor, DNI del receptor, cantidad de
  objetos en el paquete y peso del paquete en gramos. Realice un programa que contenga e
  invoque a:
  a. Un módulo que lea la información de paquetes enviados y retorne una estructura eficiente
  para buscar por DNI de emisor, que guarde para cada DNI de emisor la suma de los pesos de
  todos sus paquetes y la cantidad total de paquetes enviados. La lectura finaliza al leer un
  paquete con código de envío 0.
  b. Un módulo que reciba la estructura generada en a) y un valor X, y retorne una lista con toda
  la información de los emisores cuya cantidad de paquetes enviados sea menor a X. La lista
  debe quedar ordenada por DNI del emisor.
  c. Un módulo que reciba la estructura generada en a) y un valor D, y retorne toda la
  información del emisor con DNI D. Considere que el emisor puede no existir }

{ DECISIONES:
  El peso de UN paquete es integer (gramos). La SUMA de pesos de un emisor
  puede pasar el maximo de integer (32767) -> la suma se guarda en un real.
  a) "Eficiente para buscar por DNI de emisor" -> ABB por DNI de emisor con UN
     nodo por emisor. "Para cada DNI la suma de pesos y la cantidad" -> el
     nodo guarda DNI, acumulador y contador (codigo, DNI del receptor y
     cantidad de objetos no se guardan: no se piden en la estructura).
     Si el emisor existe se suma el peso y 1; si no, se crea con el peso y 1.
     El corte es codigo de envio = 0: se lee primero y si es 0 no se lee el resto.
  b) La cantidad NO es la clave -> hay que visitar TODOS los nodos.
     "Menor a X" -> estricto (cant < X). La lista se ordena por DNI del
     emisor, que SI es la clave -> recorrido HD - nodo - HI con agregar
     adelante: la lista queda de MENOR a MAYOR DNI (sin insertar ordenado).
  c) El DNI ES la clave -> busqueda por UN SOLO camino (hay un nodo por
     emisor). "Puede no existir" -> se devuelve un boolean (existe) junto
     con la informacion. }

type
  paquete = record
              codigo: integer;
              dniEmisor: integer;
              dniReceptor: integer;
              objetos: integer;
              peso: integer;
            end;

  infoEmisor = record
                 dni: integer;
                 sumaPesos: real;
                 cant: integer;
               end;

  arbol = ^nodoArbol;
  nodoArbol = record
                dato: infoEmisor;
                HI: arbol;
                HD: arbol;
              end;

  { Estructura del inciso b) }
  lista = ^nodoLista;
  nodoLista = record
                dato: infoEmisor;
                sig: lista;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera un paquete al azar. Primero el codigo, que es el corte:
  random(200) puede dar 0. }
procedure leerPaquete (var p: paquete);
begin
  p.codigo:= random(200);
  if (p.codigo <> 0) then
  begin
    p.dniEmisor:= random(40) + 1;              { rango chico para que se repitan }
    p.dniReceptor:= random(30000) + 1;
    p.objetos:= random(10) + 1;
    p.peso:= random(5000) + 1;
  end;
end;

{ ABB por DNI de emisor: si existe suma el peso y 1; si no, lo crea }
procedure InsertarArbol (var a: arbol; p: paquete);
begin
  if (a = nil) then
  begin
    new(a);
    a^.dato.dni:= p.dniEmisor;
    a^.dato.sumaPesos:= p.peso;
    a^.dato.cant:= 1;
    a^.HI:= nil;
    a^.HD:= nil;
  end
  else if (p.dniEmisor = a^.dato.dni) then
  begin
    a^.dato.sumaPesos:= a^.dato.sumaPesos + p.peso;
    a^.dato.cant:= a^.dato.cant + 1;
  end
  else if (p.dniEmisor < a^.dato.dni) then
    InsertarArbol(a^.HI, p)
  else
    InsertarArbol(a^.HD, p);
end;

procedure AgregarAdelante (var L: lista; ie: infoEmisor);
var
  nuevo: lista;
begin
  new(nuevo);
  nuevo^.dato:= ie;
  nuevo^.sig:= L;
  L:= nuevo;
end;

{ Recorrido COMPLETO (la cantidad no es la clave), en orden HD - nodo - HI
  con agregar adelante: la lista queda de menor a mayor DNI. }
procedure RecorrerMenosDeX (a: arbol; x: integer; var L: lista);
begin
  if (a <> nil) then
  begin
    RecorrerMenosDeX(a^.HD, x, L);
    if (a^.dato.cant < x) then
      AgregarAdelante(L, a^.dato);
    RecorrerMenosDeX(a^.HI, x, L);
  end;
end;

{ Busca un DNI bajando por un solo camino. Devuelve nil si no existe. }
function Buscar (a: arbol; d: integer): arbol;
begin
  if (a = nil) then
    Buscar:= nil
  else if (d = a^.dato.dni) then
    Buscar:= a
  else if (d < a^.dato.dni) then
    Buscar:= Buscar(a^.HI, d)
  else
    Buscar:= Buscar(a^.HD, d);
end;

procedure InformarEmisor (ie: infoEmisor);
begin
  writeln('  DNI ', ie.dni, ': ', ie.cant, ' paquetes - ', ie.sumaPesos:0:0, ' gramos');
end;

procedure InformarLista (L: lista);
begin
  if (L = nil) then
    writeln('  Ninguno');
  while (L <> nil) do
  begin
    InformarEmisor(L^.dato);
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarPaquetes (var a: arbol);
var
  p: paquete;
begin
  a:= nil;
  leerPaquete(p);
  while (p.codigo <> 0) do
  begin
    InsertarArbol(a, p);
    leerPaquete(p);
  end;
end;

{ Inciso b }
procedure EmisoresMenosDeX (a: arbol; x: integer; var L: lista);
begin
  L:= nil;
  RecorrerMenosDeX(a, x, L);
end;

{ Inciso c: devuelve la informacion del emisor d y si existe }
procedure InfoDeEmisor (a: arbol; d: integer; var ie: infoEmisor; var existe: boolean);
var
  nodo: arbol;
begin
  nodo:= Buscar(a, d);
  if (nodo = nil) then
    existe:= false
  else
  begin
    ie:= nodo^.dato;
    existe:= true;
  end;
end;


{ ==================== Programa principal ==================== }
var
  a: arbol;
  L: lista;
  x, d: integer;
  ie: infoEmisor;
  existe: boolean;
begin
  randomize;

  CargarPaquetes(a);                                          { a }

  write('Ingrese un valor X: ');
  readln(x);
  EmisoresMenosDeX(a, x, L);                                  { b }
  writeln('Emisores con menos de ', x, ' paquetes (por DNI):');
  InformarLista(L);

  write('Ingrese un DNI de emisor: ');
  readln(d);
  InfoDeEmisor(a, d, ie, existe);                             { c }
  if existe then
    InformarEmisor(ie)
  else
    writeln('El emisor con DNI ', d, ' no existe');
end.