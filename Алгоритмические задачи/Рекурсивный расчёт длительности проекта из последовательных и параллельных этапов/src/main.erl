-module(main).
-export([calc/1, main/0]).

calc({task, D}) when is_number(D) ->
    D;

calc({seq, Stages}) when is_list(Stages) ->
    lists:foldl(
        fun(Stage, Acc) ->
            calc(Stage) + Acc
        end,
        0,
        Stages
    );

calc({par, Stages}) when is_list(Stages) ->
    lists:foldl(
        fun(Stage, Acc) ->
            max(calc(Stage), Acc)
        end,
        0,
        Stages
    ).

main() ->
    Project = {seq, [
        {task, 3},
        {par, [
            {task, 2},
            {seq, [{task, 1}, {task, 4}]},
            {par, [{task, 5}, {task, 3}]}
        ]},
        {task, 2}
    ]},

    io:format("Project structure:~n~p~n~n", [Project]),
    Result = calc(Project),
    io:format("Total duration: ~p~n", [Result]).