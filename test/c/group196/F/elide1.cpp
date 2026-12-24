enum Dir { l, r }; struct V { Dir d[2]; int n; }; struct W { V v; Dir e; };
void f1() { V b = {l, 1, 2}; }
void f2() { V a[2] = {l, r, 3, 1, r, 3}; }
void f3() { W w = {l, r, 3, 4}; }
void f4() { W w[1] = {l, r, 3, 4}; }
void f5() { Dir m[2][2] = {l, r, 1, l}; }
void f7() { struct N { char *p[2]; int k; } n = {0, 1, 2}; }
V g = {l, 1, 2};
V ga[2] = {l, r, 3, l, 2, 3};
struct S { enum E { A, B }; struct T { E e[2]; int k; } t; void g() { T u = {A, 1, 2}; } };
void f8() { static V b = {l, 1, 2}; }
