/* a declaration at file scope says its parameters' deprecated types before its result's (1.6.214) */
typedef int Td __attribute__((deprecated));
typedef int Td2 __attribute__((deprecated));
Td gproto(Td2 x);
Td gobj;
Td *gp, gq;
extern Td ge;
Td gfn(Td2 x) { return x; }
Td gproto2(Td2 x), ga;
Td ga2, gproto3(Td2 x);
int gx = sizeof(Td), gy = sizeof(Td2);
Td gz = sizeof(Td2);
struct R { Td (*f)(Td2); Td m; };
typedef Td (*Fp)(Td2);
Td (*gfp)(Td2);
Td (*gfp2)(Td2) = 0;
int main(void) { Td a = sizeof(Td2); Td lp(Td2 x); Td (*q)(Td2) = 0; return a; }
