/* a static object's constant is held to its place's type (C17 6.7.9\/11) */
struct V { int *p; long n, k; }; const struct V gv = {1, 2, 3};
int main(void) { return 0; }
