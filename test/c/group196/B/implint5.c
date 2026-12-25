int g(void) { static a = 1; auto b = 2; register c = 3; const d = 4; return a + b + c + d; }
static s1 = 3; extern e1; const c1 = 3;
int h(void) { extern e2; volatile v; static *p; return v + *p; }
static f1(void) { return 1; }
