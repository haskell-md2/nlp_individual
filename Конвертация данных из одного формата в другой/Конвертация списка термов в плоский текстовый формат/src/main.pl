write_facts([]).
write_facts([student(Name, Age)|Rest]) :-
    atomic_list_concat([Name, Age], ';', Atom),
    writeln(Atom),
    write_facts(Rest).


read_and_assert_facts :-
    repeat,
    read_line_to_codes(user_input, Codes),
    (   Codes == end_of_file
    ->  !
    ;   atom_codes(LineAtom, Codes),
        split_string(LineAtom, ";", "", [NameStr, AgeStr]),
        atom_string(NameAtom, NameStr),
        number_string(Age, AgeStr),
        assertz(student(NameAtom, Age)),
        fail
    ).



read_facts_and_write :-
    repeat,
    read(Term),
    (   Term == end_of_file
    ->  !
    ;   Term = student(Name, Age),
        atomic_list_concat([Name, Age], ';', Atom),
        writeln(Atom),
        fail
    ).


demo_read :-
    writeln('Введите строки в формате name;age (Ctrl+D для завершения):'),
    read_and_assert_facts,
    writeln('Утверждённые факты:'),
    listing(student/2).

