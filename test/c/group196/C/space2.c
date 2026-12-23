typedef int __attribute__((address_space(1))) i1;
struct S { i1 m; int __attribute__((address_space(1))) *n; int __attribute__((address_space(1))) k : 3; 
  int __attribute__((address_space(1))) t[2]; struct __attribute__((address_space(1))) T { int a; } u; };
void g(i1 x, int __attribute__((address_space(1))) *y, int __attribute__((address_space(1))) z[], 
  i1 w[3]) { i1 l; int __attribute__((address_space(1))) *m; static i1 s; extern i1 e; int __attribute__((address_space(1))) aa[2]; 
  int *__attribute__((address_space(1))) *ok; int *__attribute__((address_space(1))) no; (void)sizeof(i1); }
int f1(int) __attribute__((address_space(1)));
int __attribute__((address_space(1))) __attribute__((address_space(1))) d1;
int __attribute__((address_space(1))) __attribute__((address_space(2))) d2;
__attribute__((address_space(1))) i1 d3;
i1 __attribute__((address_space(3))) *d5;
int a1[3] __attribute__((address_space(1))); 
int __attribute__((address_space(-1))) n1; 
int __attribute__((address_space(8388580))) n2; int __attribute__((address_space(8388581))) n3; 
enum { E3 = 3 }; int __attribute__((address_space(E3))) n5; int __attribute__((address_space(1 + 1))) n6;
int h(int a __attribute__((address_space(1))));
int k __attribute__((address_space(1))) __attribute__((address_space(2)));
struct __attribute__((address_space(1))) V { int a; }; struct V v; union { int a; } __attribute__((address_space(257))) w;
int main(void) { int x __attribute__((address_space(1))) = 0; static int y __attribute__((address_space(1))); struct V *p = &v; return w.a + p->a; }
void k2(void) { extern __attribute__((address_space(1))) struct V e2; __attribute__((address_space(1))) struct V l; }
