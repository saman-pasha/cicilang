struct F { int operator()(int v) const { return v; } };
struct G { F fo; };
void g();
int main() { G q{F{}}; G *p = &q; return p->fo(g()); }
