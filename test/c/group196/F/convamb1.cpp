struct Two { operator int(); operator long(); }; struct Tw { operator int(); operator double(); }; struct Tc { operator char(); operator int(); }; struct TB { operator bool(); operator int(); }; struct CB : Two { }; struct Fp { operator float(); operator double(); }; struct PQ { operator int *(); operator const int *(); operator char *(); };
void f0(Two t) { double d = t; }
void f1(Two t) { double d; d = t; double e(t); double g{t}; }
void g(double); void f2(Two t) { g(t); }
double f3(Two t) { return t; }
void f4(Tw t) { long l = t; float f1 = t; char c = t; bool b = t; }
void f5(Tc t) { long l = t; short s = t; char c = t; int i = t; }
void f6(TB t) { if (t) { } bool b = t; int i = t; double d = t; }
void f7(CB t) { double d = t; int i = t; }
void f8(Fp t) { int i = t; long double l = t; double d = t; float g = t; }
void sw(Two t) { switch (t) { } }
