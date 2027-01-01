int n = 2;
struct S { static int b[]; static int c[3];
    struct I { static int d[]; }; };
int S::I::d[n];
int S::b[3];
int main() { return S::b[1]; }
