// A VALUE FOR A NAMESPACE'S PLAIN STRUCT THAT NOTHING CONVERTS (1.6.219)
struct M { int v; }; namespace n { struct M { int v; }; struct K { K(int, int); }; struct N3 { M m; }; } struct K { K(int, int); };
struct S { int v; };
void f1(S s) { n::M m = s; }
void f2(S s) { n::M m; m = s; }
void g(n::M); void f3(S s) { g(s); }
void f4(S s) { int k = n::M{1}; }
void f5(S s) { n::K k = s; }
void f6(S s) { n::K k(s); }
void f7(S s) { n::M *p = &s; }
n::M f8(S s) { return s; }
int main() { return 0; }
