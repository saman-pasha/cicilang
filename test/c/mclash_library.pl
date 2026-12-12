%% A MACRO FILE'S CLAUSE FOR A PREDICATE THAT EXISTS (1.6.130): append/3 is a predicate of cocolog's library, and a
%% clause for it joined it, with one answer more for every caller
twice(X, bin('*', int(2), X)).
% cocolint: N1 -- the fault that this fixture holds: the compiler refuses the file before it loads it (ccl_macro_clash/2)
append(none, none, none).
