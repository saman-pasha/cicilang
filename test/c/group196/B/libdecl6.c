/* ... in a block and then at file scope (1.6.214) */
int f(void) { int puts(int); return 0; }
int puts(long);
int printf(int);
int printf(long);
int h(void) { int printf(long); return 0; }
int getenv(int);
int getenv(long);
int memcpy(int);
int memcpy(int x) { return x; }
int memcpy(long);
