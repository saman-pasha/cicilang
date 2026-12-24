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
OBJ(X, x) OBJ(Y, y)
int main() { }
