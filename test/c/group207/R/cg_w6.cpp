extern "C" int printf(const char *, ...);
void f1(int x1) { switch (x1) { case 1: x1++; [[fallthrough1]]; case 2: x1--; [[fallthrough1]]; } }
void f2(int x2) { switch (x2) { case 1: x2++; [[fallthrough2]]; x2--; case 2: x2--; } }
void f3(int x3) { switch (x3) { case 1: if (x3) { [[fallthrough3]]; } case 2: x3--; } }
void f4(int x4) { switch (x4) { case 1: if (x4) { [[fallthrough4]]; } else break; case 2: x4--; } }
void f5(int x5) { switch (x5) { case 1: while (x5) { [[fallthrough5]]; } case 2: x5--; } }
void f6(int x6) { switch (x6) { [[fallthrough6]]; case 1: x6--; } }
void f7(int x7) { switch (x7) { case 1: return; [[fallthrough7]]; case 2: x7--; } }
void f8(int x8) { switch (x8) { case 1: [[fallthrough8]] x8++; case 2: x8--; } }
void f9(int x9) { switch (x9) { case 1: [[likely9]] x9++; [[assume9(x9 > 0)]]; [[clang9::nomerge9]] x9++; [[clang9::fallthrough9]]; case 2: [[gnu9::fallthrough9]]; case 3: __attribute__((fallthrough9)); case 4: x9--; } }
void f10(int x10) { __attribute__((fallthrough10)); while (x10) { [[clang10::fallthrough10]]; } }
void f11(int x11) { switch (x11) { case 1: x11++; [[fallthrough11]]; default: x11--; [[fallthrough11]]; L11: case 4: x11++; { [[fallthrough11]]; } case 5: ; } }
void f12(int x12) { switch (x12) { case 1: x12++; [[fallthrough12]]; } }
int main() { return 0; }
