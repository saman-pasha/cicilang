%% the macro file of drop_temporary.c (1.6.214): a type macro whose own text throws away a value that has a drop. The text is read before
%% its instance is known, so nothing drops the value there, where the program's own `make(4);' is dropped at the statement's end
type_box1([T], base([], [typedef(N)]), Items) :- ccl_instance_name(box1, [T], N), ccl_c_items("typedef struct @N { own @T *p; } @N;
void @{N}_drop(@N *v) { free(v->p); }
@N @{N}_make(@T x) { @N r = {0}; r.p = (@T *)malloc(sizeof(@T)); if (r.p) *r.p = x; return r; }
void @{N}_waste(@N *v, @T x) { @{N}_make(x); }", ['N' = name(N), 'T' = type(T)], Items).
