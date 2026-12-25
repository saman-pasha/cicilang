enum E { A };
struct D { E e = 3; int k; D(int a) : e(A), k(a) {} };
struct D2 { int *p = 4; D2() : p(nullptr) {} };
struct D3 { int *p{4}; D3(int) {} };
struct D4 { int *p = 4; const char *q = 5; D4() {} };
struct D7 { int x = "a"; D7() : x(1) {} };
struct D8 { int z = nosuch; D8() : z(1) {} };
int main() { return 0; }
