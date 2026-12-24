typedef int T __attribute__((deprecated("use U")));
[[deprecated]] typedef int V;
using W [[deprecated("w")]] = int;
T a;
V b;
W c;
T f(T x);
int main() { T l = 1; return (V)l + sizeof(W); }
