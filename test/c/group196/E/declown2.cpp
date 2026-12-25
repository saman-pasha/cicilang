// a record of a declaration, of a typedef and of a block, a member's operand naming the members before it, beside a file's object of the name (1.6.219)
extern "C" int printf(const char *, ...);
int a; typedef struct { short a; decltype(a) b; } T1; typedef struct Q { short a; decltype(a) b; } T2; struct { short a; decltype(a) b; } x1; struct T3 { short a; decltype(a) b; } x2; union U1 { short a; decltype(a) b; } u1; namespace n { struct R { short a; decltype(a) b; }; }
struct S { struct { short a; decltype(a) b; } x; union { char c; decltype(c) d; } u; }; template<class A> struct Z { A p; struct Pr { decltype(*p) x; decltype(p) y; }; Pr g() const { return Pr{*p, p}; } };
int main() { struct { short a; decltype(a) b; } y; struct T4 { short a; decltype(a) b; } z; typedef struct { char a; decltype(a) b; } T5; (void)y; (void)z; int k = 4; Z<int *> w{&k}; w.g().x++;
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", (int)sizeof(T1), (int)sizeof(T2), (int)sizeof(x1), (int)sizeof(T3), (int)sizeof(u1), (int)sizeof(n::R), (int)sizeof(S), (int)sizeof(y), (int)sizeof(T4), (int)sizeof(T5), *w.g().y); }
