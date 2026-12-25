struct S { int l; }; void ex(int);
int c1(void) { return "ab".x + "ab"->x; }
int c2(void) { return -"ab"; }
int c3(void) { return ~"ab"; }
int c4(void) { "ab"++; ex("ab".x); return "ab"(); }
int c5(struct S s) { return s + "ab"; }
int c6(struct S s) { s = "ab"; if ("ab".x) return 1; return *"ab".x; }
int c7(void) { return ("ab"); }
int c8(void) { return "ab" * 2 + ("a" "b") / 2; }
int c9(char *p) { p = p + "ab"; return p % "ab"; }
void d1(void) { "ab"++; }
void d2(void) { --"ab"; }
void d3(void) { "ab" = 0; }
void d4(void) { "ab" += 1; }
void d5(void) { "ab"[0] = 1; }
void d6(void) { "ab" = "cd"; "ab".x = 3; "ab"->x++; }
void d7(int *p) { p->x = 1; p[0]->x = 1; p->x(3); (*p)(3); p(3)[1] = 2; }
