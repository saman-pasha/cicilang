struct __attribute__((unavailable("no"))) U { int a; }; struct [[deprecated]] O { int a; };
[[deprecated]] int f(O *o, U *u) { return o->a; }
__attribute__((unavailable)) int g(O *o, U *u) { return o->a; }
[[deprecated]] typedef U *PU;
[[deprecated]] extern U *gu;
