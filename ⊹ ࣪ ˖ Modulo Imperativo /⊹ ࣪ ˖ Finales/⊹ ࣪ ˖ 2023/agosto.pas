program ApellidoNombre;

{ Final - Mesa agosto - 04/08/2023 - Denuncias (municipalidad de La Plata)

  La municipalidad de la ciudad de La Plata necesita un sistema que le permita recolectar las
  denuncias realizadas por los ciudadanos. La denuncia la hace cualquier ciudadano y al
  hacerlo debe proporcionar la categoría de denuncia (1: corte de luz en la vía pública;
  2: auto mal estacionado; 3: recolección de residuos; 4: ruidos molestos; 5: semáforo en
  malfuncionamiento; 6: bache en la calle), su DNI, la dirección (número de calle y número de
  altura) y el mes, día y hora.
  Implemente en pascal:
  a) Un módulo que genere el alta de todas las denuncias almacenando toda la información en
  una estructura agrupada por categoría y ordenada por número de calle. La carga finaliza
  hasta leer el DNI igual a cero.
  b) Un módulo que reciba la estructura generada en a) y devuelva una lista de denuncias
  donde para cada número de calle se contabilice cantidad de denuncias totales y cantidad
  de denuncias realizadas en el mes de julio.
  c) Un módulo recursivo que reciba la estructura generada en b) y devuelva el número de
  calle con mayor cantidad de denuncias totales. }

{ DECISIONES:
  a) "Agrupada por categoria" (1..6) -> vector [1..6] de listas, en nil antes de
     leer. "Ordenada por numero de calle" -> cada lista con insertar ordenado
     por calle. En la lista no va la categoria (ya es el indice del vector).
     El corte es DNI = 0: se lee primero.
  b) Hay que juntar las 6 listas en UNA sola, con una entrada por calle.
     Como las 6 listas estan ordenadas por calle, se hace un MERGE: en cada
     paso se toma la denuncia de calle MINIMA entre los primeros de las 6
     listas y se avanza en esa lista. Asi las denuncias salen ordenadas por
     calle, todas juntas, y se agrupan con un CORTE DE CONTROL por calle
     (cantidad total y cantidad de julio). Cuando las 6 listas se terminan,
     el minimo devuelve una calle FIN (valor imposible) que corta todo.
     La lista resultado sale ordenada por calle -> se agrega ATRAS.
     El vector se pasa por valor: los punteros que se avanzan son una copia,
     las listas de a) no se modifican.
  c) RECURSIVO sobre la lista de b): maximo por cantidad total, guardando la
     calle (dos parametros var). Una funcion del inciso devuelve la calle. }

const
  CATS = 6;
  FIN = 32767;                                 { calle imposible: fin del merge }
  JULIO = 7;

type
  rangoCat = 1..CATS;

  { Lo que se lee }
  denunciaLeida = record
                    categoria: rangoCat;
                    dni: integer;
                    calle: integer;
                    altura: integer;
                    mes: integer;
                    dia: integer;
                    hora: integer;
                  end;

  { Lo que se guarda en la lista (sin la categoria) }
  denuncia = record
               dni: integer;
               calle: integer;
               altura: integer;
               mes: integer;
               dia: integer;
               hora: integer;
             end;

  lista = ^nodoLista;
  nodoLista = record
                dato: denuncia;
                sig: lista;
              end;

  vectorCat = array [rangoCat] of lista;

  { Estructura del inciso b) }
  infoCalle = record
                calle: integer;
                total: integer;
                julio: integer;
              end;

  listaCalles = ^nodoCalle;
  nodoCalle = record
                dato: infoCalle;
                sig: listaCalles;
              end;


{ ============================================================
  MODULOS AUXILIARES (reutilizables)
  ============================================================ }

{ Genera una denuncia al azar. Primero el DNI, que es el corte. }
procedure leerDenuncia (var d: denunciaLeida);
begin
  d.dni:= random(200);                         { 0..199: puede salir el 0 }
  if (d.dni <> 0) then
  begin
    d.categoria:= random(CATS) + 1;
    d.calle:= random(30) + 1;                  { rango chico para que se repitan }
    d.altura:= random(2000) + 1;
    d.mes:= random(12) + 1;
    d.dia:= random(28) + 1;
    d.hora:= random(24);
  end;
end;

procedure InicializarVector (var v: vectorCat);
var
  c: rangoCat;
begin
  for c:= 1 to CATS do
    v[c]:= nil;
end;

{ Inserta en la lista manteniendo el orden ascendente por calle }
procedure InsertarOrdenado (var L: lista; d: denuncia);
var
  nuevo, ant, act: lista;
begin
  new(nuevo);
  nuevo^.dato:= d;
  ant:= nil;
  act:= L;
  while (act <> nil) and (act^.dato.calle < d.calle) do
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

{ MERGE: busca la denuncia de calle minima entre los primeros de las 6 listas,
  la devuelve en d y avanza esa lista. Si todas estan vacias, d.calle = FIN. }
procedure Minimo (var v: vectorCat; var d: denuncia);
var
  c, posMin: integer;
begin
  d.calle:= FIN;
  posMin:= 0;
  for c:= 1 to CATS do
    if (v[c] <> nil) then
      if (v[c]^.dato.calle < d.calle) then
      begin
        d.calle:= v[c]^.dato.calle;
        posMin:= c;
      end;
  if (posMin <> 0) then
  begin
    d:= v[posMin]^.dato;                       { tomo la denuncia minima }
    v[posMin]:= v[posMin]^.sig;                { avanzo en esa lista }
  end;
end;

{ Agrega al FINAL de la lista usando el puntero al ultimo }
procedure AgregarAtras (var pri, ult: listaCalles; ic: infoCalle);
var
  nuevo: listaCalles;
begin
  new(nuevo);
  nuevo^.dato:= ic;
  nuevo^.sig:= nil;
  if (pri = nil) then
    pri:= nuevo
  else
    ult^.sig:= nuevo;
  ult:= nuevo;
end;

{ RECURSIVO sobre la lista: maximo por total, guardando la calle }
procedure MaximoRecursivo (L: listaCalles; var maxTotal, maxCalle: integer);
begin
  if (L <> nil) then
  begin
    if (L^.dato.total > maxTotal) then
    begin
      maxTotal:= L^.dato.total;
      maxCalle:= L^.dato.calle;
    end;
    MaximoRecursivo(L^.sig, maxTotal, maxCalle);
  end;
end;

procedure InformarCalles (L: listaCalles);
begin
  while (L <> nil) do
  begin
    writeln('  Calle ', L^.dato.calle, ': ', L^.dato.total, ' denuncias (',
            L^.dato.julio, ' en julio)');
    L:= L^.sig;
  end;
end;


{ ============================================================
  MODULOS DE LOS INCISOS
  ============================================================ }

{ Inciso a }
procedure CargarDenuncias (var v: vectorCat);
var
  dl: denunciaLeida;
  d: denuncia;
begin
  InicializarVector(v);
  leerDenuncia(dl);
  while (dl.dni <> 0) do
  begin
    d.dni:= dl.dni;
    d.calle:= dl.calle;
    d.altura:= dl.altura;
    d.mes:= dl.mes;
    d.dia:= dl.dia;
    d.hora:= dl.hora;
    InsertarOrdenado(v[dl.categoria], d);
    leerDenuncia(dl);
  end;
end;

{ Inciso b: MERGE de las 6 listas + CORTE DE CONTROL por calle.
  v se recibe por valor: se avanza sobre una copia de los punteros. }
procedure DenunciasPorCalle (v: vectorCat; var res: listaCalles);
var
  d: denuncia;
  ic: infoCalle;
  ult: listaCalles;
begin
  res:= nil;
  ult:= nil;
  Minimo(v, d);
  while (d.calle <> FIN) do
  begin
    ic.calle:= d.calle;                                   { arranca una calle }
    ic.total:= 0;
    ic.julio:= 0;
    while (d.calle = ic.calle) do                         { misma calle }
    begin
      ic.total:= ic.total + 1;
      if (d.mes = JULIO) then
        ic.julio:= ic.julio + 1;
      Minimo(v, d);
    end;
    AgregarAtras(res, ult, ic);                           { cambio de calle }
  end;
end;

{ Inciso c }
function CalleMasDenuncias (L: listaCalles): integer;
var
  maxTotal, maxCalle: integer;
begin
  maxTotal:= -1;
  maxCalle:= 0;
  MaximoRecursivo(L, maxTotal, maxCalle);
  CalleMasDenuncias:= maxCalle;
end;


{ ==================== Programa principal ==================== }
var
  v: vectorCat;
  res: listaCalles;
begin
  randomize;

  CargarDenuncias(v);                                         { a }

  DenunciasPorCalle(v, res);                                  { b }
  writeln('Denuncias por calle:');
  InformarCalles(res);

  writeln('Calle con mas denuncias: ', CalleMasDenuncias(res));   { c }
end.