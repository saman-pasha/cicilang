struct P { int a; }; struct B { explicit operator bool() const { return true; } }; union U { int a; }; typedef P PT; enum F { b };
P gp; B gb; U gu; PT gt; F gf; void vf();
int f1(int x) __attribute__((enable_if(gp, "no")));
int f3(int x) __attribute__((enable_if(gu, "no")));
int f4(int x) __attribute__((enable_if(gt, "no")));
int f6(P x) __attribute__((enable_if(x, "no")));
int f7(P x) __attribute__((enable_if(x.a, "no")));
int f8(int x) __attribute__((enable_if(vf(), "no")));
int f9(P *x) __attribute__((enable_if(*x, "no")));
