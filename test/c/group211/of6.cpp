extern "C" int printf(const char *, ...);
int t = 7;
int main() { int t = 5; { union { int t; float f; }; t = 9; } printf("%d %d\n", t, ::t); }
