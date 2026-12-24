extern "C" int printf(const char *, ...);
unsigned long cur;
struct Z { Z(); ~Z(); int id() const { return (int)((unsigned long)this - cur); } };
struct Y : Z { int y = 1; };
struct X : virtual Z { int x = 2; };
struct W : Z, virtual X { int w = 3; };
struct V : X, Z { int v = 4; };
struct U : virtual V, W { };
struct T : virtual Z, virtual X { virtual int t() { return 5; } };
Z::Z() { printf(" Z@%d", id()); }
Z::~Z() { printf(" ~Z@%d", id()); }
struct Set { unsigned long a; Set(unsigned long p, const char *n) : a(p) { cur = p; if (n) printf("\n%s", n); } ~Set() { cur = a; printf("\n"); } };
#define OBJ(C, c) extern C c; Set c##1((unsigned long)&c, #C); C c; Set c##2((unsigned long)&c, 0);
OBJ(X, x) OBJ(Y, y) OBJ(W, w) OBJ(V, v) OBJ(U, u) OBJ(T, t)
int main() { printf("\n%d %d %d %d %d %d\n", (int)sizeof x, (int)sizeof y, (int)sizeof w, (int)sizeof v, (int)sizeof u, (int)sizeof t); X *px = &w; Z *pz = px; printf("%d %d\n", (int)((char *)pz - (char *)&w), t.t()); }
