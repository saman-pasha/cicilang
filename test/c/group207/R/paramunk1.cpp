// AN UNNAMED PARAMETER OF AN UNKNOWN TYPE WITH A DEFAULT ARGUMENT (1.6.219)
int f1(nosuch = 1);
int f2(int, nosuch = 1);
int f3(int, nosuch = 1, int k = 2);
int f4(nosuch x = 1);
int f5(int, char8_t = u8'a');
int f6(char8_t c = 'a');
int f7(int, nosuch);
int f8(nosuch *p = 0);
int f9(int, nosuch = 1) { return 0; }
struct S { int m(int, nosuch = 1); int n(nosuch k = 3) { return 1; } };
int main() { return f9(1); }
