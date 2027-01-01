struct Bits { unsigned a : 3; signed b : 4; bool c : 1; unsigned : 0; int d : 20; };
Bits g = { 1, -3, true, -77 };
int f() { Bits b = { 1, -3, true, -77 }; return b.d; }
struct Q { int a; int : 5; char c; }; Q q = { 1, 30 }; int h(int v) { Q r{ v, v }; return r.c; }
struct Z { static const Bits s; static constexpr Bits t = { 1, 2, false, -5 }; int u; }; const Bits Z::s = { 1, -3, true, -77 };
