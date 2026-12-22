// FLAGS: -Wall -Wextra
int printf(const char *, ...);
enum E { Z = 1 }; enum W { WA = 3000000000u, WB = 2 }; enum G { GA = 1 };
int f(void) { int s = sizeof(enum E); { enum E { B = -1 } e = B, *p = &e; s += *p < 0; } return s + sizeof(enum E); }
int g(void) { enum W w0 = WB; { enum W { X = 1 } a = X; int k = sizeof(enum W) + sizeof a + sizeof(w0) * 10 + sizeof(WB) * 100 + sizeof(X) * 1000; enum W c = X; { enum W { Y = 3000000000u }; k += sizeof(enum W) * 10000 + sizeof(c) * 100000; } return k + sizeof(enum W); } }
int h(void) { typedef enum G { GB = 3000000000u } T; T t = GB; struct { enum G m; } s = {GB}; enum G arr[2]; return sizeof(T) + sizeof(enum G) + sizeof s + sizeof arr + (t == s.m); }
int i(void) { int k = 0; enum E { A = 1 }; { enum E { A = 3000000000u, C = A + 1 }; enum E v = C; k += sizeof(enum E) * 10 + (v > (3000000000u)) + _Generic(v, long: 100, int: 200, unsigned: 300, default: 400); } for (int j = 0; j < 1; j++) { enum E { A = 5 }; enum E v = A; switch (v) { case A: k += 1000; } k += sizeof(enum E); } return k + sizeof(enum E); }
int main(void) { int s = 0; { enum E { A = 3000000000u }; s += sizeof(enum E); } enum E { O = 7 }; { enum E e = O; (void)e; s += sizeof(enum E) * 10; { enum E { A = 1 }; s += sizeof(enum E) * 100; } } printf("%d %d %d %d %d\n", s, f(), g(), h(), i()); }
