// the classes whose VTTs and construction tables test/cpp/link/vtts_helper.cpp (clang++) and vtts_main.cpp (cicilang++) share
// (1.6.151): each constructor and destructor notes the virtual calls that it makes, so that a base variant that read the other
// compiler's VTT one place off notes another number, or stops. XD's constructor and destructor are the main unit's and XT's the
// helper's, whose code hands XD's base variant its part of XT's VTT; YD's are the helper's and YT's the main unit's; KD's key
// function is the main unit's and its constructor inline, so that clang++'s code names KD's VTT, `_ZTT2KD', the main unit's;
// MX's are the main unit's and MD's the helper's, and MX's base variant stores the table of P2 inside the virtual base V2; the
// destructors are virtual, and clang++'s tables of the helper's classes name the main unit's thunks (thunks.h)
#ifndef VTTS_H
#define VTTS_H
extern int vlog[96];
extern int vn;
inline void vnote(int k) { if (vn < 96) vlog[vn++] = k; }
struct VB { int vb = 3; virtual int fc() const { return 3; } virtual ~VB() { vnote(fc()); } };
struct VD : virtual VB { int vd = 4; VD() { vnote(fc()); } ~VD() { vnote(fc()); } int fc() const override { return 30 + vd; } };
struct VD2 : virtual VB { int v2 = 5; VD2() { vnote(g2()); vnote(fc()); } ~VD2() { vnote(g2()); } virtual int g2() const { return 7; } };
struct XD : VD, VD2 { int d = 6; XD(); ~XD(); int fc() const override { return 90 + d; } int g2() const override { return 80 + v2; } };
struct XT : XD { int t = 1; XT(); ~XT(); int g2() const override { return 11; } };
struct YD : VD, VD2 { int d = 7; YD(); ~YD(); int fc() const override { return 70 + d; } int g2() const override { return 60 + v2; } };
struct YT : YD { int t = 2; YT(); ~YT(); int fc() const override { return 22; } };
struct KD : VD, VD2 { int k = 8; __attribute__((always_inline)) KD() { vnote(fc()); vnote(g2()); } virtual int key() const; int fc() const override { return 100 + k; } };
struct P1 { int p1 = 1; virtual int f1() const { return 1; } virtual ~P1() {} };
struct P2 { int p2 = 2; virtual int f2() const { return 2; } virtual ~P2() {} };
struct V2 : P1, P2 { int v = 3; };
struct MX : virtual V2 { int x = 4; MX(); ~MX(); int f2() const override { return 40 + x; } };
struct MD : MX { int m = 5; MD(); };
void helper_run();
#endif
