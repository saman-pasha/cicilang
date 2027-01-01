%% tag<T> holds a name that it owns and a value, as autodrop.pl's track<T> does; its drop and its clone print the name, and
%% a kept<T> has no clone
type_tag([T], base([], [typedef(N)]), Items) :-
    ccl_instance_name(tag, [T], N),
    ccl_c_items("typedef struct @N { own char *tag; @T val; } @N;
@N @{N}_make(const char *tag, @T v) { @N t = { strdup(tag), v }; return t; }
@N @{N}_clone(const @N *t) { @N r = { t->tag ? strdup(t->tag) : (char *)0, t->val }; printf(\"clone %s\\n\", t->tag ? t->tag : \"nothing\"); return r; }
void @{N}_drop(@N *t) { if (t->tag) printf(\"drop %s\\n\", t->tag); free(t->tag); }", ['N' = name(N), 'T' = type(T)], Items).
tagged(types([T]), Tag, V, call(id(F), [Tag, V])) :- ccl_instance_name(tag, [T], N), atom_concat(N, '_make', F).
