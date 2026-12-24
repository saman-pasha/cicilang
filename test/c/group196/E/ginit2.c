/* a static object's constant is held to its place's type (C17 6.7.9\/11) */
char c; int *p = &c;
int main(void) { return 0; }
