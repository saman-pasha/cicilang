// ... in clang++'s words (1.6.219)
struct O { int id; O &m() { return *this; } virtual O &n() { return *this; } O v() { return *this; } }; O g; O &gr(int) { return g; } O gv(int) { return g; }
int main() { O b; 
  O (O::*pv)() = &O::v; O (*fv)(int) = gv;
  (b.*pv)().id = 3;
  fv(1).id = 4;
  (*fv)(1).id = 4;
  (b.*pv)().id++;
  &(b.*pv)().id; }
struct O2 { int id; O2 v() { return *this; } ~O2() {} }; O2 g8; O2 gv8(int) { return g8; }
int f8() { O2 b; O2 (O2::*pv)() = &O2::v; O2 (*fv)(int) = gv8;
  gv8(1).id = 3;
  fv(1).id = 4;
  b.v().id = 5;
  (b.*pv)().id = 6;
  O2{3}.id = 6;
  O2(b).id = 6;
  gv8(1).id++; }
