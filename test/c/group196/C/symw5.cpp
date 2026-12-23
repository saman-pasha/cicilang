__attribute__((section("abc"))) int s1;
__attribute__((section("abc"))) const int s2 = 3;
__attribute__((section("abc"))) int s3() { return 1; }
class A { int x;
#pragma GCC visibility push(hidden)
    int y;
#pragma GCC visibility pop
};
