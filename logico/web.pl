:- encoding(utf8).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_json)).

:- consult(rbac).

:- http_handler(root(rbac/usuarios), http_usuarios, []).
:- http_handler(root(rbac/permisos), http_permisos, []).
:- http_handler(root(rbac/puede), http_puede, []).

:- initialization(iniciar, main).

iniciar :-
    http_server(http_dispatch, [port(8000)]),
    thread_get_message(_).

http_usuarios(_Peticion) :-
    findall(_{usuario: U, rol: R}, rol(U, R), Usuarios),
    reply_json_dict(Usuarios).

http_permisos(Peticion) :-
    http_parameters(Peticion, [usuario(U, [atom, default('')])]),
    findall(P, puede(U, P), Todos),
    sort(Todos, Permisos),
    reply_json_dict(_{usuario: U, permisos: Permisos}).

http_puede(Peticion) :-
    http_parameters(Peticion, [
        usuario(U, [atom, default('')]),
        permiso(P, [atom])
    ]),
    decision(U, P, Decision),
    codigo(Decision, Codigo),
    reply_json_dict(_{decision: Decision}, [status(Codigo)]).

codigo(permitido, 200).
codigo(prohibido, 403).
codigo(no_identificado, 401).