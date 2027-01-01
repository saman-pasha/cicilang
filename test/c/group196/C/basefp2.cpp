struct N { int (*f)(int); }; struct G : N { int z; };
int main() { G g{}; G *p = &g; g.f(1, 2); p->f(); g.q(1); p->q(1); }
