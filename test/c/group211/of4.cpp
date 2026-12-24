extern "C" int printf(const char *, ...);
int t = 100;
int main() { int x = 0; for (int t = 0; t < 3; t++) if (t == 1) x += ::t; else x += t; printf("%d\n", x); }
