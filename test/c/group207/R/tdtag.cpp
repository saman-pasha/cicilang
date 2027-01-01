// A TYPEDEF OF A CLASS BY ITS OWN NAME BEFORE THE CLASS (1.6.207; [dcl.typedef]/4): no other type of the name
extern "C" int printf(const char *, ...);
typedef struct Y Y; struct Y { int k; };
typedef class Z Z; class Z { public: int k; };
typedef union U U; union U { int k; char c; };
int main() { Y y; Z z; U u; y.k = 1; z.k = 2; u.k = 3; printf("%d %d %d\n", y.k, z.k, u.k); return 0; }
