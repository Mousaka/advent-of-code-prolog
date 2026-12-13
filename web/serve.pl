/* Static file server for the browser pages, in Scryer Prolog.

   Run from the repo root (files are served relative to the current directory):
       scryer-prolog web/serve.pl            % port 8000
       scryer-prolog web/serve.pl -- 8080    % other port
   then open http://localhost:8000/  (redirects to the start page, web/index.html).

   Needs a Scryer newer than 0.10.0: the 0.10.0 HTTP server never answers.

   This uses the primitives behind library(http/http_server) directly, because
   that library sends file(...) and bytes(...) bodies with format("~s"), which
   UTF-8 encodes every byte >= 128 and so corrupts binary files like the .wasm.
*/
:- use_module(library(files)).
:- use_module(library(os)).
:- use_module(library(lists)).
:- use_module(library(format)).
:- use_module(library(iso_ext)).

:- initialization(main).

main :-
    argv(Args),
    args_port(Args, Port),
    phrase(format_("0.0.0.0:~d", [Port]), Addr),
    '$http_listen'(Addr, Listener, "", "", 32768),
    format("Serving ~s at http://localhost:~d/~n", [".", Port]),
    serve(Listener).

args_port([], 8000).
args_port([A|_], Port) :- number_chars(Port, A).

serve(Listener) :-
    '$http_accept'(Listener, Method, Path, Headers, _Query, _Body, Handle),
    respond(Method, Path, Headers, Handle, Code),
    log_request(Path, Code, Method),
    serve(Listener).

% Live-reload polls are not logged, they come several times a second.
log_request(Path, Code, Method) :-
    (   append("/__mtime/", _, Path) -> true
    ;   format("~d ~a ~s~n", [Code, Method, Path])
    ).

% Path is the request path as chars, e.g. "/2026/3_wasm.html".
% Headers are the request headers as terms, e.g. 'if-none-match'("...").
respond(Method, Path, Headers, Handle, Code) :-
    (   Method == get, Path = "/"
    ->  Code = 307,
        '$http_answer'(Handle, Code, [location("/web/index.html")], Out),
        close(Out)
    ;   % Live reload: GET /__mtime/2026/3.pl answers that file's
        % modification time (whole seconds) as text. Pages poll it.
        Method == get, append("/__mtime/", File, Path), safe(File), file_exists(File)
    ->  Code = 200,
        file_modification_time(File, T),
        '$http_answer'(Handle, Code, ['content-type'("text/plain"), 'cache-control'("no-store")], Out),
        format(Out, "~q", [T]),
        close(Out)
    ;   % Files. "no-cache" makes the browser ask every time, and the ETag lets
        % us answer 304 (no body) when its copy is current. Without it, every
        % page load sent the 4 MB Scryer .wasm again (~1.5 s).
        Method == get, Path = ['/'|File], File = [_|_], safe(File), file_exists(File)
    ->  etag(File, ETag),
        (   member('if-none-match'(ETag), Headers)
        ->  Code = 304,
            '$http_answer'(Handle, Code, [etag(ETag), 'cache-control'("no-cache")], Out),
            close(Out)
        ;   Code = 200,
            extension(File, Ext),
            content_type(Ext, Type),
            '$http_answer'(Handle, Code, ['content-type'(Type), 'cache-control'("no-cache"),
                                          etag(ETag)], Out),
            setup_call_cleanup(open(File, read, In, [type(binary)]),
                               copy_bytes(In, Out),
                               (close(In), close(Out)))
        )
    ;   Code = 404,
        '$http_answer'(Handle, Code, ['content-type'("text/plain")], Out),
        format(Out, "Not Found", []),
        close(Out)
    ).

% The modification time is in whole seconds; the size also catches most
% edits made within the same second.
etag(File, ETag) :-
    file_modification_time(File, T),           % a date: ['Y'="2026", m="12", ...]
    file_size(File, Size),
    maplist(time_field(T), ['Y',m,d,'H','M','S'], Fs),
    append(Fs, Stamp),
    phrase(format_("\"~s-~d\"", [Stamp, Size]), ETag).

time_field(T, K, V) :- memberchk(K=V, T).

copy_bytes(In, Out) :-
    get_byte(In, B),
    copy_bytes_(B, In, Out).

% Deterministic (indexes on the comparison), so setup_call_cleanup can close
% the streams right away; a leftover choice point would keep them open.
copy_bytes_(B, In, Out) :-
    compare(Ord, B, -1),
    copy_bytes_(Ord, B, In, Out).

copy_bytes_(=, _, _, _).
copy_bytes_(>, B, In, Out) :-
    put_byte(Out, B),
    get_byte(In, B1),
    copy_bytes_(B1, In, Out).

% No ".." anywhere: stay inside the served directory.
safe(File) :- \+ append(_, ['.','.'|_], File).

% Ext is what follows the last "." of the file name (empty if none).
extension(File, Ext) :-
    reverse(File, Rev),
    (   append(RevExt, ['.'|_], Rev), \+ member('.', RevExt), \+ member('/', RevExt)
    ->  reverse(RevExt, Ext)
    ;   Ext = []
    ).

content_type(Ext, Type) :-
    (   mime(Ext, Type0) -> Type = Type0
    ;   Type = "application/octet-stream"
    ).

mime("html", "text/html; charset=utf-8").
mime("js",   "text/javascript; charset=utf-8").
mime("mjs",  "text/javascript; charset=utf-8").
mime("wasm", "application/wasm").
mime("json", "application/json").
mime("css",  "text/css").
mime("pl",   "text/plain; charset=utf-8").
mime("txt",  "text/plain; charset=utf-8").
mime("md",   "text/plain; charset=utf-8").
mime("ts",   "text/plain; charset=utf-8").
mime("svg",  "image/svg+xml").
mime("png",  "image/png").
