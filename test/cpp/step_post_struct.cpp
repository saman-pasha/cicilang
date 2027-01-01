// A STEP OVER A PLAIN STRUCT (1.6.130; [expr.post.incr]/1): `q--' over a struct with no operator-- is refused in
// clang++'s words; its `sub nsw %struct.s' reached LLVM's parser
struct s { int v; };
int main() {
    s q = { 1 };
    q--;
    return q.v;
}
