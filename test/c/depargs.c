// deprecated with arguments that are no strings is no attribute (1.6.169): clang's parse refuses it, and a use of the name
// says no word of a deprecated name; with no argument, an empty list, one string or two it is the attribute
int d1(void) { short v __attribute__((deprecated(1))) = 2; return v; }
int d2(void) { short v __attribute__((deprecated("s", 1))) = 3; return v; }
int d3(void) { short v __attribute__((deprecated("s", "t"))) = 4; return v; }
int d4(void) { short v __attribute__((deprecated())) = 5; return v; }
int d5(void) { short v __attribute__((deprecated)) = 6; return v; }
int d6(void) { short v __attribute__((deprecated("a" "b"))) = 7; return v; }
__attribute__((deprecated(1, 2))) int d7(void);
int d8 __attribute__((deprecated(2)));
int main(void) { return d1() + d2() + d3() + d4() + d5() + d6() + d7() + d8; }
