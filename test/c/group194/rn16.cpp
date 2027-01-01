extern "C" int printf(const char *, ...); namespace n { long v = 2; int f(int x) { return x; } } int main() { int &w = n::v; }
