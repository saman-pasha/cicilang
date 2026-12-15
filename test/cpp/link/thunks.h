// the classes whose thunks test/cpp/link/thunks_helper.cpp (clang++) and thunks_main.cpp (cicilang++) share (1.6.151): TX's
// overrides and destructor and TW's are the main unit's, defined out of their classes, and TY's and TZ's tables, the helper's,
// name the main unit's Itanium thunks -- TX's of a fixed adjustment from its second base, TW's through the vcall offset of its
// virtual base TV, a construction table's among them; RX's and RW's are the helper's, and the main unit's RY and RZ name
// clang++'s thunks
#ifndef THUNKS_H
#define THUNKS_H
extern int tlog[64];
extern int tn;
inline void tnote(int k) { if (tn < 64) tlog[tn++] = k; }
struct TB1 { int a = 1; virtual int f() const { return 1; } virtual ~TB1() { tnote(-11); } };
struct TB2 { int b = 2; virtual int g() const { return 2; } virtual ~TB2() { tnote(-12); } };
struct TX : TB1, TB2 { int x = 3; int g() const override; ~TX() override; };
struct TY : TX { int y = 4; TY(); ~TY() override; };
struct TV { int v = 5; virtual int h() const { return 5; } virtual ~TV() { tnote(-15); } };
struct TW : virtual TV { int w = 6; TW(); int h() const override; ~TW() override; };
struct TZ : TW { int z = 7; TZ(); ~TZ() override; };
struct RX : TB1, TB2 { int x = 8; int g() const override; ~RX() override; };
struct RY : RX { int y = 9; ~RY() override { tnote(y); } };
struct RW : virtual TV { int w = 10; RW(); int h() const override; ~RW() override; };
struct RZ : RW { int z = 11; ~RZ() override { tnote(z); } };
void helper_run();
TB2 *make_ry();
TV *make_rz();
#endif
