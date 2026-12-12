// A STEP OVER A PLAIN STRUCT (1.6.130; [expr.pre.incr]/1): `++q' over a struct with no operator++ is refused in
// clang++'s words; it was `not lowered yet: no_operator(++)'
struct s { int v; };
int main() {
    s q = { 1 };
    ++q;
    return q.v;
}
