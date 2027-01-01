extern "C" int printf(const char *, ...);
struct { int a; int g() { return a; } } ob = { 1 }; struct { int b; } pl = { 2 }; union { int i; float f; } un = { 3 }; auto ob2 = ob; auto pl2 = pl; auto un2 = un; auto *pp = &pl;
typedef struct { int z; } Z; Z z = { 4 }; auto z2 = z; struct { int k; } ar[2] = { { 5 }, { 6 } }; auto ar2 = ar[1]; struct H { struct { int q; } in; } h = { { 7 } }; auto in2 = h.in;
int main() {
  struct { int a; int g() { return a; } } lob = { 11 }; struct { int b; } lpl = { 12 }; union { int i; float f; } lun = { 13 }; auto lob2 = lob; auto lpl2 = lpl; auto lun2 = lun; auto &lr = lpl; lr.b++;
  auto ob3 = ob; auto pl3 = pl; auto un3 = un; auto a3 = ar[0]; auto i3 = h.in; auto [x] = pl; auto p3 = &pl; p3->b = 22; for (auto e : ar) printf("%d ", e.k);
  auto f = [] { struct { int m; } o = { 9 }; return o; }; auto fo = f(); auto fm = f().m; ob3 = ob; pl3 = pl2; lob2 = lob;
  printf("%d %d %d %d %d %d %d %d\n", ob2.g(), pl2.b, un2.i, pp->b, z2.z, ar2.k, in2.q, x);
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", lob2.g(), lpl2.b, lun2.i, ob3.g(), pl3.b, un3.i, a3.k, i3.q, lpl.b, fo.m, fm);
}
