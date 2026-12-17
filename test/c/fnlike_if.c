/* A name that nothing defines before a `(' in a condition, for the driver gate (1.6.166): clang's `function-like macro 'FOO'
   is not defined' */
#if FOO(1)
int a;
#else
int b;
#endif
#if defined(BAR) && BAR(2)
int c;
#endif
#if 0 && ZED(3)
int d;
#endif
#if 1 || ZED(3)
int e;
#endif
#if ZED (3) > 1
int f;
#endif
int main(void) { return 0; }
