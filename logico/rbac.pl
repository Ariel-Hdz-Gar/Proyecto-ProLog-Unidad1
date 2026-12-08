:- encoding(utf8).

% Niveles: hereda(R, S) indica que R está justo arriba de S
hereda(usuario, visitante).
hereda(moderador, usuario).
hereda(admin, moderador).

% Permiso directo de cada rol
directo(visitante, ver).
directo(usuario, registrar).
directo(moderador, editar).
directo(admin, borrar).

% Usuarios de ejemplo (uno por rol)
usuario(pedro).
usuario(luis).
usuario(ana).
usuario(dora).

rol(pedro, visitante).
rol(luis, usuario).
rol(ana, moderador).
rol(dora, admin).

% Reglas de herencia y permisos
tiene(R, P) :-
    directo(R, P).
tiene(R, P) :-
    hereda(R, S),
    tiene(S, P).

puede(U, P) :-
    rol(U, R),
    tiene(R, P).

% Decisión para la cáscara HTTP
decision(Usuario, Permiso, Decision) :-
    (   puede(Usuario, Permiso)
    ->  Decision = permitido
    ;   usuario(Usuario)
    ->  Decision = prohibido
    ;   Decision = no_identificado
    ).