// enumerators by a path
extern "C" int printf(const char *, ...);
enum { A = 4 }; int f(const int &x) { return x; }
int main() { const int &a = A; for (int i = 0; i < 2; i++) { const int &b = A; printf("%d ", f(b) + f(A)); } enum { Z = 9 }; const int &z = Z; auto &&w = A; const auto &v = Z; printf("%d %d %d %d\n", a, z, w, v); }
