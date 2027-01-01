// ... and what builds: a reference that a pointer to a function or to a member gives (1.6.219)
struct O { int id; O &m() { return *this; } virtual O &n() { return *this; } virtual ~O() {} O v() { return *this; } }; O g; O &gr(int) { return g; } O gv(int) { return g; }
int main() { O b; O &(*fp)(int) = gr; O &(O::*pm)() = &O::m; O *p = &b; O &(*tab[2])(int) = {gr, gr}; struct H { O &(*f)(int); O &(O::*q)(); } h = {gr, &O::m};
  fp(1).id = 5;
  (*fp)(1).id = 6;
  auto l = [&]() -> O & { return b; };
  l().id = 7;
  (p->*pm)().id = 8;
  tab[1](2).id = 9;
  h.f(1).id++;
  (b.*h.q)().id++;
  (b.*pm)().id += 2;
  int &q = (b.*pm)().id;
  (p->*h.q)().id++;
  return b.id - 12 + g.id + q; }
