// a constexpr variable of a floating value that its type holds not, and of a pointer past its array's end (1.6.214)
constexpr int ff(double d) { return (int) d; }
constexpr int gg(float d) { return (int) d; }
constexpr int a1 = ff(3e10);
constexpr int a2 = ff(1e300);
constexpr int a3 = ff(123456789012.5);
constexpr int a4 = gg(4e9f);
constexpr int a5 = ff(-2147483649.0);
constexpr int a6 = ff(-2147483648.5);
constexpr unsigned a7 = (unsigned) -0.5;
constexpr unsigned a8 = (unsigned) -1.0;
constexpr int a9 = (int) 2147483648.0;
constexpr int b1 = ff(0.5) / 0;
constexpr int b2 = (int) 1.2345678901234e15;
constexpr int b3 = (int) 1.0e16;
constexpr int b4 = (int) 1.5e25;
constexpr bool b5 = 1e20;
constexpr int b6 = (int) 4294967296.0f;
constexpr int b7 = (int) 1.0e15;
constexpr int b8 = (int) 99999999999999999999.0;
constexpr int b9 = (int) 1e21f;
constexpr int ar[3] = {1, 2, 3};
constexpr const int *p = ar + 4;
constexpr const int *q = &ar[4];
constexpr const int *r = ar - 1;
constexpr const int *g(int k) { return ar + k; }
constexpr const int *s = g(5);
static_assert(ff(1e10) == 0);
