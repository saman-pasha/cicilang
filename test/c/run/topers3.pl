%% OPERATORS ON INSTANCES, PART 3 (1.6.130): the truth value of an instance, its `!', and its steps.
%% tally<T>: a number in a struct. Its truth value is whether the number is not zero (`_bool'): `if (a)', `while (a)',
%% `a && b', `a ? x : y' and `!a' ask it. `++a' and `--a' change it and give it (`_inc', `_dec'); `a++' and `a--'
%% change it and give the value before (`_post_inc', `_post_dec')
type_tally([T], base([], [typedef(N)]), Items) :- ccl_instance_name(tally, [T], N),
    ccl_c_items("typedef struct @N { @T v; } @N;
int @{N}_bool(const @N *a) { return a->v != 0; }
@N @{N}_inc(@N *a) { a->v += 1; return *a; }
@N @{N}_dec(@N *a) { a->v -= 1; return *a; }
@N @{N}_post_inc(@N *a) { @N r = *a; a->v += 1; return r; }
@N @{N}_post_dec(@N *a) { @N r = *a; a->v -= 1; return r; }", ['N' = name(N), 'T' = type(T)], Items).
%% toggle<>: a struct whose `!' is its own function, `_not', which counts its calls; its truth value is another function
type_toggle([], base([], [typedef(N)]), Items) :- ccl_instance_name(toggle, [], N),
    ccl_c_items("typedef struct @N { int on, nots, asks; } @N;
int @{N}_bool(@N *a) { a->asks += 1; return a->on; }
int @{N}_not(@N *a) { a->nots += 1; return !a->on; }", ['N' = name(N)], Items).
%% plain<>: a struct with none of them
type_plain([], base([], [typedef(N)]), Items) :- ccl_instance_name(plain, [], N),
    ccl_c_items("typedef struct @N { int v; } @N;", ['N' = name(N)], Items).
