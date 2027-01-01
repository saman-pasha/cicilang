int g2() { int P = 3; int r = P; { struct P { char c[2]; int k() { return 7; } }; P q = {'x'}; r += (int)sizeof(P) + (int)alignof(P) + P().k() + P{}.k(); P *z = &q; r += (int)sizeof(P[2]) + (int)sizeof(P *) + ((P *)z)->c[1] + static_cast<P *>(z)->k(); } return r + P; }
int g5() { int P = 3; int r = P; { typedef struct { char c[2]; } P; P q = {'x'}; r += (int)sizeof(P) + (int)alignof(P); P *z = &q; r += (int)sizeof(P[2]) + (int)sizeof(P *) + ((P *)z)->c[1]; } return r + P; }
struct Q { char c[2]; int k() { return 7; } };
int g6() { int P = 3; int r = P; { using P = Q; P q = {'x'}; r += (int)sizeof(P) + P().k() + P{}.k(); P *z = &q; r += (int)sizeof(P *) + ((P *)z)->c[1] + static_cast<P *>(z)->k(); } return r + P; }
struct P3 { int x, y; };
int g3() { int P = 3; struct P3 p = {P, P + 1}; { struct P { char c; }; P q = {'x'}; P r = q; return (int)sizeof(P) + p.y + (r.c == 'x'); } }
extern "C" int printf(const char *, ...); int main() { printf("%d %d %d %d\n", g2(), g5(), g6(), g3()); }
