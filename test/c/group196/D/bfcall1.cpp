int fn();
struct S { int a : fn(); };
struct S2 {
 int a : fn() + 1;
 static const int k = 3;
 int b : k;
 int m;
};
enum { A = fn() };
int fn2(int);
struct S4 { int a : fn2(1); };
