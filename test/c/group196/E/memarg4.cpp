extern "C" int printf(const char *, ...); struct S { int m; double d; }; 
template<int *P> struct Get { int at() const { return *P; } }; int gg = 4; int main() { printf("%d\n", Get<&gg>().at()); }
