// the definitions of externdef_b.cpp's objects (1.6.172): extern definitions that the run time makes, a namespace's among them
int f() { return 6; }
struct Pt { int x, y; };
extern const int dyn = f();
extern const Pt dp = {f(), 2};
namespace n { extern const int nd = f() + 1; }
