// a reference bound to an object of static storage as a fortified destination (1.6.214)
extern "C" void *memset(void *, int, unsigned long);
struct S { char b[4]; };
static S t; S w[3];
S &gu = t; char (&ga)[4] = w[1].b; const S &gc = t; S &&gr = S(); S *gp = &t; S &gd = *gp;
S &gn();
S &ge = gn();
struct U { S &m; U() : m(t) {} void f() { memset(&m, 0, 9); } };
void f(S &pp) { S &u = t; memset(&u, 0, 9); memset(u.b, 0, 9); static char q[3]; char (&r)[3] = q; memset(r, 0, 5);
  S l; S &lr = l; memset(&lr, 0, 9);
  S &u2 = u; memset(&u2, 0, 9);
  memset(&gu, 0, 9);
  memset(ga, 0, 13);
  memset((void *)&gc, 0, 9);
  memset(&gr, 0, 9);
  memset(&gd, 0, 9);
  memset(&ge, 0, 9);
  S &e = w[1]; memset(&e, 0, 13);
  S &x = pp; memset(&x, 0, 13);
  auto &au = t; memset(&au, 0, 13);
  static S &sr = t; memset(&sr, 0, 13);
  const S &cr = t; memset((void *)&cr, 0, 13);
  char &ch = t.b[1]; memset(&ch, 0, 13);
  S &&rv = S(); memset(&rv, 0, 13);
  S &wi = w[pp.b[0]]; memset(&wi, 0, 13);
}
