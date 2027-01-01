// a name of another language before two declarators: of each, a type tag once; and init_priority of a block's object (1.6.218)
__attribute__((btf_type_tag)) int a, b;
__attribute__((btf_decl_tag)) int c, d;
void f(void) { __attribute__((btf_decl_tag)) int e, g; (void)e; (void)g; }
typedef __attribute__((btf_type_tag)) int t, u;
extern long w; struct K { K(); }; extern K k;
void f1() { extern long w __attribute__((init_priority("s"))); }
void f2() { extern long w __attribute__((init_priority(1000))); }
void f3() { extern long w __attribute__((init_priority)); }
void f4() { extern long w __attribute__((init_priority())); }
void f5() { extern long w __attribute__((init_priority(1, 2))); }
void f6() { extern K k __attribute__((init_priority(1000))); }
void f7() { extern K k __attribute__((init_priority("s"))); }
void f8() { static K k __attribute__((init_priority(1000))); }
void f9() { K k __attribute__((init_priority(1000))); }
extern K k __attribute__((init_priority(1000)));
extern long w __attribute__((init_priority(1000)));
void g3() { static K k __attribute__((init_priority("s"))); static K k3 __attribute__((init_priority)); }
void g4() { K k __attribute__((init_priority("s"))); }
int main() { return 0; }
