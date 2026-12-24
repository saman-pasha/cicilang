%% A MACRO FILE'S CLAUSE FOR A PREDICATE THAT EXISTS (1.6.130): append/3 is a predicate of cocolog's library, and a
%% clause for it joined it, with one answer more for every caller
twice(X, bin('*', int(2), X)).
%% (cocolog 4.0.0 lets a program define a library's name; the compiler's own clauses call this one, so it refuses the file still, ccl_macro_clash/2)
append(none, none, none).
