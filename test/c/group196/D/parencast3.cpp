struct It { int *p; }; typedef It T2; namespace n { struct N { int z; }; }
void f(int *e) { It(e + 0); It{e}; (void)T2(e); (void)T2{e}; (void)n::N(2); (void)n::N{2}; new It(e); new It{e}; (void)(It)e; }
template <class T> T t(int k) { return T(k); }
