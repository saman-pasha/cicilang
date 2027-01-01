// FLAGS: -w
extern "C" int printf(const char *, ...);
int main() { { static union { int m; struct { unsigned u : 2, w : 6; }; }; u = 2; w = 5; printf("%d %d\n", m, (int)w); } { union { int m; struct { short h, k; }; }; m = 0; h = 4; k = 5; printf("%d %d\n", h, k); } }
