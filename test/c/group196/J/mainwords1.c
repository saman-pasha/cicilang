/* 1.6.214: C's rules of the program's entry, the parameters' types and `inline' errors, the rest -Wmain's words */
#ifdef ONE
void main(void) { nosuch(); }
#elif defined TWO
static double main(void) { return 1.5; }
#elif defined THREE
int main(int argc, int argv, int envp, int more, int still) { return zz; }
#elif defined FOUR
long main(argc, argv) int argc; char **argv; { }
#elif defined FIVE
int main;
int f(void) { return main + zz; }
#elif defined SIX
_Noreturn const int main(int argc, ...) { for (;;) ; }
#elif defined SEVEN
inline int main(int argc, char *argv[], char *envp[]) { return zz; }
#else
char *main(int argc) { return 0; }
#endif
