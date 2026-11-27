% Sistema experto de reservas de hotel
% Matemáticas Discretas I - Universidad del Valle
%
% Si se abre en SWI-Prolog para hacer consultas interactivas,
% comentar la línea ":- initialization(main)." que sigue.

:- initialization(main).

% --- Hechos ---

% habitacion(Numero, Tipo, Capacidad, PrecioNoche)
habitacion(1, sencilla, 2, 80000).
habitacion(2, doble, 4, 140000).
habitacion(3, suite, 2, 250000).
habitacion(4, doble, 3, 120000).
habitacion(5, suite, 4, 300000).
habitacion(6, sencilla, 1, 60000).

% Habitaciones ocupadas o en mantenimiento
no_disponible(2).
no_disponible(5).

% --- Reglas ---

% Una habitación está disponible si existe y no está en la lista anterior
disponible(Num) :-
    habitacion(Num, _, _, _),
    \+ no_disponible(Num).

% Verifica que la habitación exista, esté libre y tenga cupo suficiente
puede_alojar(Num, Personas) :-
    disponible(Num),
    habitacion(Num, _, Capacidad, _),
    Personas > 0,
    Personas =< Capacidad.

% Costo total: suma el precio de la noche Noches veces.
% Caso base: cero noches cuestan cero.
costo_estadia(Num, 0, 0) :-
    habitacion(Num, _, _, _).

% Caso recursivo: una noche más el costo de las noches restantes
costo_estadia(Num, Noches, Total) :-
    Noches > 0,
    habitacion(Num, _, _, Precio),
    Restantes is Noches - 1,
    costo_estadia(Num, Restantes, Subtotal),
    Total is Precio + Subtotal.

% Reserva válida: hay cupo, hay noches y el total cabe en el presupuesto
reserva_valida(Num, Personas, Noches, Presupuesto, Total) :-
    puede_alojar(Num, Personas),
    Noches > 0,
    costo_estadia(Num, Noches, Total),
    Total =< Presupuesto.

% Explica por qué no se puede hacer una reserva.
% El orden de las cláusulas importa: se reporta la primera causa que falla.
razon_rechazo(Num, _, _, _, 'la habitacion no existe') :-
    \+ habitacion(Num, _, _, _),
    !.

razon_rechazo(Num, _, _, _, 'la habitacion no esta disponible') :-
    no_disponible(Num),
    !.

razon_rechazo(Num, Personas, _, _, 'el numero de personas debe ser mayor que cero') :-
    habitacion(Num, _, _, _),
    Personas =< 0,
    !.

razon_rechazo(Num, Personas, _, _, 'la habitacion no tiene capacidad para tantas personas') :-
    habitacion(Num, _, Capacidad, _),
    Personas > Capacidad,
    !.

razon_rechazo(_, _, Noches, _, 'el numero de noches debe ser mayor que cero') :-
    Noches =< 0,
    !.

razon_rechazo(Num, _, Noches, Presupuesto, 'el presupuesto es insuficiente') :-
    costo_estadia(Num, Noches, Total),
    Total > Presupuesto.

% Conjuntos de habitaciones construidos con findall
habitaciones_disponibles(Lista) :-
    findall(Num, disponible(Num), Lista).

habitaciones_para(Personas, Lista) :-
    findall(Num, (disponible(Num), puede_alojar(Num, Personas)), Lista).

% ===== PRUEBAS (solo GNU Prolog) =====

% Lista las habitaciones disponibles y usa fail para forzar el backtracking
listar_disponibles :-
    habitacion(Num, Tipo, Capacidad, Precio),
    disponible(Num),
    write('Habitacion '), write(Num), write(': '),
    write(Tipo), write(', capacidad '), write(Capacidad),
    write(', $'), write(Precio), write(' por noche'), nl,
    fail.
listar_disponibles.

probar_reserva(Num, Personas, Noches, Presupuesto) :-
    (   reserva_valida(Num, Personas, Noches, Presupuesto, Total)
    ->  write('Habitacion '), write(Num), write(', '), write(Personas),
        write(' personas, '), write(Noches), write(' noches: total $'),
        write(Total), write('. Reserva VALIDA.'), nl
    ;   write('Habitacion '), write(Num), write(': reserva RECHAZADA'), nl
    ).

probar_rechazo(Num, Personas, Noches, Presupuesto) :-
    razon_rechazo(Num, Personas, Noches, Presupuesto, Motivo),
    write('Habitacion '), write(Num), write(': '), write(Motivo), nl.

main :-
    write('===== SISTEMA EXPERTO DE RESERVAS DE HOTEL ====='), nl,
    nl,
    write('--- (a) Habitaciones disponibles ---'), nl,
    listar_disponibles,
    nl,
    write('--- (b) Reserva exitosa ---'), nl,
    probar_reserva(1, 2, 3, 300000),
    nl,
    write('--- (c) Reservas rechazadas ---'), nl,
    probar_rechazo(2, 2, 2, 300000),
    probar_rechazo(1, 3, 2, 300000),
    probar_rechazo(3, 1, 4, 500000),
    nl,
    write('--- Conjuntos con findall ---'), nl,
    habitaciones_disponibles(Disponibles),
    write('Habitaciones disponibles: '), write(Disponibles), nl,
    habitaciones_para(2, ParaDos),
    write('Habitaciones disponibles para 2 personas: '), write(ParaDos), nl,
    nl,
    write('Fin de las pruebas.'), nl,
    halt.
