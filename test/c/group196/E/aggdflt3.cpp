extern "C" int printf(const char *, ...);
struct K { int v[2] = {4, 1}; int w = v[1] + v[0]; }; struct P { int z; K k; }; struct Q { int z; K k[2]; };
int main() { P p = {1, {}}; P q = {2}; P r[2] = {{1, {{5, 6}}}}; Q s = {1, {{{2, 2}}}}; printf("%d %d %d %d %d %d\n", p.k.w, q.k.w, r[0].k.w, r[1].k.w, s.k[0].w, s.k[1].w); }
