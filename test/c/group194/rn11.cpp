extern "C" int printf(const char *, ...); namespace n { int m[2][2] = {{1, 2}, {3, 4}}; } int main() { int &e = n::m[0][1]; e = 9; printf("%d\n", n::m[0][1]); }
