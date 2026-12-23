namespace N { signed char c = 300; static int d = 1.5; struct S { static constexpr signed char k = 301; int m[2] = {1.5f > 1, 2}; }; }
signed char e = 302;
int main() { signed char z = 303; return N::c + N::d + e + z; }
