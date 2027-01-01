extern "C" int printf(const char *, ...);
enum { n = 3 };
void f(int n) { const int & r = n; n = 9; printf("%d\n", r); }
int main() { f(1); }
