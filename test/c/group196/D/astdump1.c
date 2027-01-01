/* -ast-dump of a file with errors says what -fsyntax-only says of it: a character that begins no token, and the errors after it */
#define MT int
int f(void) { MT @; return 0; }
int g(void) { int a = 1 return a; }
int h(void) { return missing; }
