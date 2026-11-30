struct F { int operator()(int v) const { return v; } };
class G { public: F fo; int k = 0; int get() { return k; } };
void g();
int main() { G q; G *p = &q; return p->fo(g()); }
