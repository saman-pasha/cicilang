// a path to the name declared
extern "C" int printf(const char *, ...);
int k = 7; namespace v { int v = 2; int u = 3; }
int main() { { int &k = ::k; k++; } { int *k = &::k; ++*k; } { int k = ::k + 1; printf("%d ", k); } int v = v::v + v::u; printf("%d %d\n", v, k); }
