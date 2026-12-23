// a global's words among the later globals', one that the run time makes too (1.6.196)
struct P { signed char a; int b; int c = 3; };
namespace N {
  signed char c = 300;
  static int d = 1.5;
  struct S { 
    static constexpr signed char k = 301;
    int m[2] = {1, 2};
  };
  signed char c2 = 304;
}
signed char e = 302;
P ga[2] = { P{1, 2}, P{(signed char)3} };
int fn(signed char);
int h = fn(305);
signed char e2 = 306;
struct T { static const signed char w = 307; static signed char z; void f() { signed char y = 308; } };
signed char T::z = 310;
int main() { signed char z = 303; return N::c + N::d + e + z; }
