int main(void) { int n = 0; goto a; a: __attribute__((hot)) n++; goto b; b: __attribute__((cold, unused)); return n; }
