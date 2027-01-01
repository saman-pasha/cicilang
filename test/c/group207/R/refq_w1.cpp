extern "C" int printf(const char *, ...);
struct V1 { int k; int f() & { return 1; } int h() && { return 2; } int m() & { return 1; } int m(int) & { return 1; } int n() && { return 1; } int n(int) && { return 1; } int c() const && { return 1; } int d() volatile & { return 1; } int e() const volatile & { return 1; } };
int go1() { V1 v{}; const V1 w{}; V1{}.f(); v.h(); V1{}.m(); v.n(); v.c(); w.c(); w.h(); w.f(); V1{}.d(); V1{}.e(); (&v)->h(); (&w)->f(); return 0; }
struct V2 { int k; bool operator!() & { return 1; } V2 &operator++() & { return *this; } int operator[](int i) & { return i; } int operator()(int i) & { return i; } V2 *operator->() & { return this; } operator int() & { return 1; } int operator+(int i) && { return i; } int operator<(int) & { return 1; } int operator*() && { return 1; } };
int go2() { V2 v{}; !V2{}; ++V2{}; V2{}[1]; V2{}(1); V2{}->k; int i = V2{}; v + 1; V2{} < 1; *v; return 0; }
struct V3 { int k; int f() & { return 1; } int g() { return V3{}.f() + static_cast<V3 &&>(*this).f(); } int h() && { return this->f() + f(); } int i() && { return h(); } int j() { return h() + this->h(); } int q() const & { return 1; } int r() { return V3{}.q(); } };
template <class T> int t3(T a) { return T{}.f() + a.h(); }
int go3() { V3 v{}; t3(v); return 0; }
struct B4 { int f() & { return 1; } int h() && { return 1; } }; struct V4 : B4 { int k; using B4::h; }; struct W4 { V4 v; V4 &r; V4 mk() { return v; } V4 &mr() { return v; } };
int go4() { V4 v{}; W4 w{{}, v}; V4{}.f(); v.h(); w.mk().f(); w.mr().h(); w.v.h(); W4{{}, v}.v.f(); W4{{}, v}.r.f(); W4{{}, v}.r.h(); (1 ? v : V4{}).f(); (0, v).h(); return 0; }
struct V5 { int k; int operator[](int i) & { return i; } int operator()(int i) & { return i; } V5 *operator->() & { return this; } };
int go5() { V5{}[1]; V5{}(1); V5{}->k; return 0; }
struct V6 { int k; bool operator!() & { return 1; } }; struct W6 { operator int() & { return 1; } }; struct X6 { explicit operator bool() && { return 1; } };
int go6() { X6 x; !V6{}; int i = W6{}; int j = W6{} + 1; if (x) { } while (W6{}) { } !W6{}; switch (W6{}) { } return x ? 1 : 0; }
struct B7 { int f() & { return 1; } int h() && { return 1; } }; struct V7 : B7 { int k; using B7::h; }; struct W7 { V7 v; V7 &r; V7 mk() { return v; } V7 &mr() { return v; } };
int go7() { V7 v{}; W7 w{{}, v}; V7{}.f(); v.h(); w.mk().f(); return 0; }
struct W8 { operator int() & { return 1; } }; struct X8 { explicit operator bool() && { return 1; } }; struct Y8 { operator bool() { return 1; } }; struct Z8 { explicit operator bool() { return 1; } };
int go8() { X8 x; const Y8 y{}; const Z8 z{};
if (x) { }
while (W8{}) { }
bool a = !W8{};
int r = x ? 1 : 0;
if (y) { }
if (z) { }
for (; y; ) { }
do { } while (z);
bool b = !y;
bool c = y && true;
bool d = true || z;
r = y ? 1 : 2;
bool e = y;
return 0; }
int main() { return 0; }
