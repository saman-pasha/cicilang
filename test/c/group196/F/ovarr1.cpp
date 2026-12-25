// overloads by references to arrays: their bounds, their const and their value category
extern "C" int printf(const char *, ...);
int w1(int (&)[3]) { return 1; } int w1(int (&&)[3]) { return 2; } int w1(const int (&)[2]) { return 3; }
int w2(int (&&)[3]) { return 2; } int w2(const int (&)[2]) { return 3; }
int w3(int (&&)[2]) { return 2; } int w3(const int (&)[2]) { return 3; }
int w4(const int (&)[2]) { return 4; }  int w4(int (&)[2]) { return 5; }
int w5(int (&)[2]) { return 5; } int w5(const int (&)[2]) { return 4; }
int w6(int (&)[2]) { return 5; } int w6(int (&)[3]) { return 4; }
int w7(const int (&&)[2]) { return 7; } int w7(const int (&)[2]) { return 8; }
int main() { int a[3] = {}, b[2] = {}; const int c[2] = {}; typedef const int (&&CR)[2]; typedef int (&&R)[2];
 printf("%d %d %d %d\n", w1(static_cast<CR>(c)), w1(a), w1(static_cast<int (&&)[3]>(a)), w1(c));
 printf("%d %d %d\n", w2(static_cast<CR>(c)), w2(c), w2(static_cast<int (&&)[3]>(a)));
 printf("%d %d %d %d\n", w3(static_cast<CR>(c)), w3(c), w3(static_cast<R>(b)), w3(b));
 printf("%d %d %d %d\n", w4(c), w4(b), w5(c), w5(b));
 printf("%d %d %d %d %d\n", w6(a), w6(b), w7(static_cast<CR>(c)), w7(c), w7(static_cast<R>(b)));
 return 0; }
