#include <cstdio>
#include <typeinfo>
// THE VTTS BY THE ITANIUM ABI (1.6.151; 2.6.2): each class's VTT, `_ZTT', read through an asm label, each entry's offset to
// top and type_info named as clang++'s VTT has them -- D's primary table, its plain bases' parts, its secondary pointers in a
// pre-order of its bases, its virtual bases' parts; a diamond, a diamond as a base, a base inside a virtual base, a primary
// beside a virtual base, a nearly empty virtual primary, a virtual base over a virtual base, a later virtual base, a plain
// base before its own virtual base (HX), a part of nested parts as a base (Top2, Mid2), two virtual bases' parts (WW); and
// the virtual calls that the constructors make while each part is built, `seen'
#include <cstdio>
#include <typeinfo>
struct VB { int vb = 3; virtual int fc() const { return 3; } virtual ~VB() {} };
struct VD : virtual VB { int vd = 4; int fc() const override { return 30 + vb + vd; } };
struct VD2 : virtual VB { int v2 = 5; virtual int g2() const { return 7; } };
struct Dia : VD, VD2 { int d = 6; int fc() const override { return 99; } };
struct Top : Dia { int t = 1; int g2() const override { return 11; } };
struct P1 { int p1 = 1; virtual int f1() const { return 1; } virtual ~P1() {} };
struct P2 { int p2 = 2; virtual int f2() const { return 2; } virtual ~P2() {} };
struct V2 : P1, P2 { int v = 3; };
struct X2 : virtual V2 { int x = 4; int f2() const override { return 40; } };
struct D2 : X2 { int d = 5; };
struct A4 { int a = 1; virtual int fa() const { return 1; } virtual ~A4() {} };
struct X4 : A4, virtual VB { int x = 2; int fc() const override { return 22; } };
struct D4 : X4 { int d = 3; };
struct NE { virtual int ne() const { return 1; } virtual ~NE() {} };
struct NX : virtual NE { int x = 2; int ne() const override { return 20 + x; } };
struct ND : NX { int d = 3; };
struct BC { int c = 1; virtual int fc() const { return 1; } virtual ~BC() {} };
struct BB : virtual BC { int b = 2; int fc() const override { return 2 + b; } };
struct BA : virtual BB { int a = 3; int fc() const override { return 30 + a; } };
struct BZ : BA { int z = 4; };
struct LP { int p = 1; virtual int fp() const { return 1; } virtual ~LP() {} };
struct LQ { int q = 2; virtual int fq() const { return 2; } virtual ~LQ() {} };
struct LL : LP, virtual LQ { int l = 3; int fq() const override { return 30 + l; } };
struct LM : LL { int m = 4; };
struct C1 { int c1 = 1; virtual int g1() const { return 1; } virtual ~C1() {} };
struct C3 : virtual C1 { int c3 = 3; int g1() const override { return 3; } };
struct C4 : C3 { int c4 = 4; };
struct Q1 { int p1 = 1; virtual int f1() const { return 1; } virtual ~Q1() {} };
struct Q2 { int p2 = 2; virtual int f2() const { return 2; } virtual ~Q2() {} };
struct U2 : Q1, Q2 { int v = 3; };
struct W : virtual U2 { int w = 4; int f2() const override { return 40; } };
struct Z : W, virtual U2 { int z = 5; int f1() const override { return 50; } };
struct T1 : virtual BC { int t1 = 1; };
struct T2 : virtual T1 { int t2 = 2; int fc() const override { return 22; } };
struct T3 : T2 { int t3 = 3; };
struct HA { int a = 1; virtual int fa() const { return 1; } virtual ~HA() {} };
struct HV { int v = 2; virtual int fv() const { return 2; } virtual ~HV() {} };
struct HB : virtual HV { int b = 3; int fv() const override { return 30 + b; } };
struct HX : HA, HB { int x = 4; int fv() const override { return 40 + x; } };
struct HY : HX { int y = 5; };
int seen[16], ns;
struct Top2 : Top { int t2 = 2; Top2() { seen[ns++] = static_cast<VB *>(this)->fc(); } int g2() const override { return 22; } };
struct Mid : Top { Mid() { seen[ns++] = static_cast<VB *>(this)->fc(); seen[ns++] = static_cast<VD2 *>(this)->g2(); } int g2() const override { return 33; } };
struct Mid2 : Mid { Mid2() { seen[ns++] = static_cast<VD2 *>(this)->g2(); } int g2() const override { return 44; } };
struct WA { int a = 1; virtual int fw() const { return 1; } virtual ~WA() {} };
struct W1 : virtual WA { int w1 = 2; W1() { seen[ns++] = fw(); } int fw() const override { return 20 + w1; } };
struct W2 : virtual WA { int w2 = 3; W2() { seen[ns++] = fw(); } };
struct WW : virtual W1, virtual W2 { int ww = 4; int fw() const override { return 70 + ww; } };
extern "C" {
extern const void *const v__ZTT2VD[] __asm__("_ZTT2VD");
extern const void *const v__ZTT3Dia[] __asm__("_ZTT3Dia");
extern const void *const v__ZTT3VD2[] __asm__("_ZTT3VD2");
extern const void *const v__ZTT3Top[] __asm__("_ZTT3Top");
extern const void *const v__ZTT2D2[] __asm__("_ZTT2D2");
extern const void *const v__ZTT2D4[] __asm__("_ZTT2D4");
extern const void *const v__ZTT2X2[] __asm__("_ZTT2X2");
extern const void *const v__ZTT2X4[] __asm__("_ZTT2X4");
extern const void *const v__ZTT2ND[] __asm__("_ZTT2ND");
extern const void *const v__ZTT2NX[] __asm__("_ZTT2NX");
extern const void *const v__ZTT2BZ[] __asm__("_ZTT2BZ");
extern const void *const v__ZTT2BA[] __asm__("_ZTT2BA");
extern const void *const v__ZTT2BB[] __asm__("_ZTT2BB");
extern const void *const v__ZTT2LM[] __asm__("_ZTT2LM");
extern const void *const v__ZTT2LL[] __asm__("_ZTT2LL");
extern const void *const v__ZTT2C4[] __asm__("_ZTT2C4");
extern const void *const v__ZTT2C3[] __asm__("_ZTT2C3");
extern const void *const v__ZTT1Z[] __asm__("_ZTT1Z");
extern const void *const v__ZTT1W[] __asm__("_ZTT1W");
extern const void *const v__ZTT2T3[] __asm__("_ZTT2T3");
extern const void *const v__ZTT2T2[] __asm__("_ZTT2T2");
extern const void *const v__ZTT2T1[] __asm__("_ZTT2T1");
extern const void *const v__ZTT2HY[] __asm__("_ZTT2HY");
extern const void *const v__ZTT2HX[] __asm__("_ZTT2HX");
extern const void *const v__ZTT2HB[] __asm__("_ZTT2HB");
extern const void *const v__ZTT4Top2[] __asm__("_ZTT4Top2");
extern const void *const v__ZTT4Mid2[] __asm__("_ZTT4Mid2");
extern const void *const v__ZTT3Mid[] __asm__("_ZTT3Mid");
extern const void *const v__ZTT2WW[] __asm__("_ZTT2WW");
extern const void *const v__ZTT2W1[] __asm__("_ZTT2W1");
extern const void *const v__ZTT2W2[] __asm__("_ZTT2W2");
}
static void show(const char *n, const void *const *v, int k) {
  std::printf("%s:", n);
  for (int i = 0; i < k; i++) { const long *e = (const long *)v[i]; const std::type_info *ti = (const std::type_info *)(const void *)e[-1]; std::printf(" [%ld %s]", e[-2], ti->name()); }
  std::printf("\n");
}

int main() {
  VD a; Dia b; Top c; D2 d; D4 e; X2 f; X4 g; ND nd; BZ bz; LM lm; C4 c4; Z z; T3 t3; HY hy; Top2 tp; Mid2 m2; WW ww;
  Q2 *q = &z;
  std::printf("%d %d %d %d %d %d %d %d %d %d %d\n", a.fc(), b.fc(), c.g2(), d.f2(), e.fc(), static_cast<NE *>(&nd)->ne(), static_cast<BC *>(&bz)->fc(), static_cast<LQ *>(&lm)->fq(), static_cast<C1 *>(&c4)->g1(), q->f2(), static_cast<BC *>(&t3)->fc());
  std::printf("%d %d %d %d:", static_cast<HV *>(&hy)->fv(), static_cast<VB *>(&tp)->fc(), static_cast<VD2 *>(&m2)->g2(), static_cast<WA *>(&ww)->fw()); for (int i = 0; i < ns; i++) std::printf(" %d", seen[i]); std::printf("\n");
  show("_ZTT2VD", v__ZTT2VD, 2);
  show("_ZTT3Dia", v__ZTT3Dia, 7);
  show("_ZTT3VD2", v__ZTT3VD2, 2);
  show("_ZTT3Top", v__ZTT3Top, 10);
  show("_ZTT2D2", v__ZTT2D2, 6);
  show("_ZTT2D4", v__ZTT2D4, 4);
  show("_ZTT2X2", v__ZTT2X2, 3);
  show("_ZTT2X4", v__ZTT2X4, 2);
  show("_ZTT2ND", v__ZTT2ND, 4);
  show("_ZTT2NX", v__ZTT2NX, 2);
  show("_ZTT2BZ", v__ZTT2BZ, 8);
  show("_ZTT2BA", v__ZTT2BA, 5);
  show("_ZTT2BB", v__ZTT2BB, 2);
  show("_ZTT2LM", v__ZTT2LM, 4);
  show("_ZTT2LL", v__ZTT2LL, 2);
  show("_ZTT2C4", v__ZTT2C4, 4);
  show("_ZTT2C3", v__ZTT2C3, 2);
  show("_ZTT1Z", v__ZTT1Z, 6);
  show("_ZTT1W", v__ZTT1W, 3);
  show("_ZTT2T3", v__ZTT2T3, 8);
  show("_ZTT2T2", v__ZTT2T2, 5);
  show("_ZTT2T1", v__ZTT2T1, 2);
  show("_ZTT2HY", v__ZTT2HY, 8);
  show("_ZTT2HX", v__ZTT2HX, 5);
  show("_ZTT2HB", v__ZTT2HB, 2);
  show("_ZTT4Top2", v__ZTT4Top2, 13);
  show("_ZTT4Mid2", v__ZTT4Mid2, 16);
  show("_ZTT3Mid", v__ZTT3Mid, 13);
  show("_ZTT2WW", v__ZTT2WW, 8);
  show("_ZTT2W1", v__ZTT2W1, 2);
  show("_ZTT2W2", v__ZTT2W2, 2);

  return 0;
}
